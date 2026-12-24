#!/usr/bin/env bash
# Local test for tools/check_c_api.sh.
#
#   test_check_c_api.sh
#
# Compiles small C sources into a stand-in kit archive and stand-in shared
# libraries in a temp dir, and asserts check_c_api.sh accepts a library with
# every entry and rejects an incomplete library, a library that does not load
# and an archive it cannot take the entry list from.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/tools/check_c_api.sh"
FAILURES=0

fail() { echo "FAIL: $*"; FAILURES=$((FAILURES + 1)); }
ok()   { echo "ok: $*"; }

TMPD="$(mktemp -d)"
[ -n "$TMPD" ] && [ -d "$TMPD" ] || { echo "FAIL: could not create a temporary directory"; exit 1; }
trap 'rm -rf "$TMPD"' EXIT
cd "$TMPD" || exit 1

must() { "$@" || { echo "FAIL: could not prepare the test: $*"; exit 1; }; }

# The kit's C interface member: two entries, and a module procedure that is
# not part of the C interface.
cat > c_interface.c <<'EOC'
#include <float.h>
double get_huge_double(void) { return DBL_MAX; }
int get_line_pow(void) { return 0; }
void __c_interface_mod_MOD_helper(void) {}
EOC
echo 'int ramses(void) { return 0; }' > ramses.c
echo 'int engine_internal(void) { return 0; }' > other.c
for m in c_interface ramses other; do must gfortran -c "$m.c" -o "$m.o"; done
must ar rcs kit.a other.o ramses.o c_interface.o
must ar rcs no_interface.a other.o ramses.o

# Stand-in libraries. None exports the module procedure or engine_internal.
HUGE_OK='#include <float.h>
double get_huge_double(void) { return DBL_MAX; }'
HUGE_BAD='double get_huge_double(void) { return 1.0; }'
LINE_POW='int get_line_pow(void) { return 0; }'
RAMSES='int ramses(void) { return 0; }'
library() {   # library <name> <source line>...
    local name="$1"; shift
    printf '%s\n' "$@" > "$name.c"
    must gfortran -shared -fPIC "$name.c" -o "$name.so"
}
library complete    "$HUGE_OK"  "$LINE_POW" "$RAMSES"
library no_line_pow "$HUGE_OK"  "$RAMSES"
library no_ramses   "$HUGE_OK"  "$LINE_POW"
library empty       'int unrelated(void) { return 0; }'
library wrong_huge  "$HUGE_BAD" "$LINE_POW" "$RAMSES"
echo "not a library" > text.so
echo "not an archive" > text.a

run() { OUT="$(bash "$SCRIPT" "$@" 2>&1)"; RC=$?; echo "$OUT"; }
rejected() {   # rejected <description> <expected text>
    [ "$RC" -eq 1 ] && ok "$1 exits 1" || fail "$1 exited $RC"
    printf '%s\n' "$OUT" | grep -q -- "$2" && ok "$1: reports '$2'" || fail "$1: no '$2' in the output"
    printf '%s\n' "$OUT" | grep -q '^OK:' && fail "$1 prints an OK line"
}

# --- usage ---------------------------------------------------------------
run
[ "$RC" -eq 2 ] && ok "no args exits 2" || fail "no args exited $RC"

# --- complete library ----------------------------------------------------
run complete.so kit.a gfortran
[ "$RC" -eq 0 ] && ok "complete library exits 0" || fail "complete library exited $RC"
[ "$(printf '%s\n' "$OUT" | grep -c '^OK: .* 3 ')" -eq 1 ] \
    && ok "one OK line counts the 3 entries" || fail "no single OK line with the count 3"

# --- incomplete libraries ------------------------------------------------
run no_line_pow.so kit.a gfortran
rejected "library without get_line_pow" "get_line_pow"
printf '%s\n' "$OUT" | grep -q 'get_huge_double' && fail "names an entry that is present"

run no_ramses.so kit.a gfortran
rejected "library without ramses" "does not export ramses"

run empty.so kit.a gfortran
rejected "library without any entry" "get_huge_double"
rejected "library without any entry" "get_line_pow"

run wrong_huge.so kit.a gfortran
rejected "library with a wrong get_huge_double" "get_huge_double returns"

# --- libraries that do not load ------------------------------------------
run text.so kit.a gfortran
rejected "file that is not a library" "cannot load"

run absent.so kit.a gfortran
rejected "missing library" "absent.so"

# --- archives without an entry list --------------------------------------
run complete.so no_interface.a gfortran
rejected "archive without c_interface.o" "c_interface.o"

run complete.so text.a gfortran
rejected "file that is not an archive" "text.a"

run complete.so absent.a gfortran
rejected "missing archive" "absent.a"

# --- nm with CRLF line ends ----------------------------------------------
# A native Windows nm ends its lines with \r\n; a stand-in on PATH does the
# same on every platform.
mkdir fakebin
cat > fakebin/nm <<EOS
#!/usr/bin/env bash
"$(command -v nm)" "\$@" | awk '{ sub(/\r\$/, ""); printf "%s\r\n", \$0 }'
EOS
chmod +x fakebin/nm
OLD_PATH="$PATH"
PATH="$TMPD/fakebin:$PATH"
run complete.so kit.a gfortran
PATH="$OLD_PATH"
[ "$RC" -eq 0 ] && ok "nm with CRLF line ends exits 0" || fail "nm with CRLF line ends exited $RC"

# --- compiler ------------------------------------------------------------
run complete.so kit.a definitely-not-a-compiler
rejected "missing compiler" "could not compile"

# --- a path with a space -------------------------------------------------
mkdir "with space"
cp complete.so no_line_pow.so kit.a "with space/"
run "with space/complete.so" "$TMPD/with space/kit.a" gfortran
[ "$RC" -eq 0 ] && ok "path with a space exits 0" || fail "path with a space exited $RC"
run "$TMPD/with space/no_line_pow.so" "with space/kit.a" gfortran
rejected "incomplete library in a path with a space" "get_line_pow"

echo ""
if [ "$FAILURES" -eq 0 ]; then
    echo "PASS: all assertions held"
    exit 0
fi
echo "$FAILURES failure(s)"
exit 1

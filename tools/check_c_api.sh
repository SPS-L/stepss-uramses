#!/usr/bin/env bash
# Verify that a built shared library exports the whole C interface of its kit.
#
#   check_c_api.sh <shared-library> <kit-archive> <compiler>
#
# The entry list is read from the kit archive itself: every global function of
# its member c_interface.o except the module procedures (names with _MOD_),
# plus `ramses`, which comes from ramses.o. The script compiles
# tools/check_c_api.c with <compiler> (the gfortran driver compiles C too) and
# runs it. The driver loads the library at run time, the way a host process
# does, and looks up every entry; it is never linked against the library or
# the archive.
#
# A linker accepts a shared library with missing entries without a word, so
# each Makefile runs this check right after the library link.
#
# Exits 0 when every entry is there, 1 when one is missing, the library does
# not load or the entry list cannot be read, 2 on usage error.
set -u

if [ $# -ne 3 ]; then
    echo "usage: $0 <shared-library> <kit-archive> <compiler>" >&2
    exit 2
fi
LIB="$1"
ARCHIVE="$2"
CC="$3"
TOOLS="$(cd "$(dirname "$0")" && pwd)"

[ -f "$LIB" ]     || { echo "ERROR: shared library '$LIB' not found."; exit 1; }
[ -f "$ARCHIVE" ] || { echo "ERROR: kit archive '$ARCHIVE' not found."; exit 1; }
# A path without a directory would be searched for on the loader's path.
LIB="$(cd "$(dirname "$LIB")" && pwd)/$(basename "$LIB")"
# A native Windows program cannot open an MSYS2 path such as /c/x.
command -v cygpath >/dev/null 2>&1 && LIB="$(cygpath -m "$LIB")"

# Mach-O symbol names carry a leading underscore. dlopen lives in libdl on
# glibc before 2.34.
PREFIX=""
DL_LIB=""
case "$(uname -s)" in
    Darwin) PREFIX="_" ;;
    Linux)  DL_LIB="-ldl" ;;
esac

TMPD="$(mktemp -d)"
[ -n "$TMPD" ] && [ -d "$TMPD" ] || { echo "ERROR: could not create a temporary directory."; exit 1; }
trap 'rm -rf "$TMPD"' EXIT

if ! nm -g "$ARCHIVE" > "$TMPD/symbols" 2> "$TMPD/nm.log"; then
    echo "ERROR: nm cannot read the kit archive '$ARCHIVE':"
    cat "$TMPD/nm.log"
    exit 1
fi
# nm prints "member.o:" before the symbols of each member. A native Windows nm
# ends its lines with \r\n.
ENTRIES="$(awk -v prefix="$PREFIX" '
    { sub(/\r$/, "") }
    /:$/ { inside = ($0 ~ /(^|[(:\/])c_interface\.o\)?:$/); next }
    inside && $2 == "T" && $3 !~ /_MOD_/ { print substr($3, length(prefix) + 1) }
' "$TMPD/symbols")"
if [ -z "$ENTRIES" ]; then
    echo "ERROR: found no C interface entries in member c_interface.o of '$ARCHIVE'."
    exit 1
fi

# Unquoted: the compiler may carry arguments, as in "ccache gfortran".
if ! $CC -o "$TMPD/check_c_api" "$TOOLS/check_c_api.c" $DL_LIB > "$TMPD/compile.log" 2>&1; then
    echo "ERROR: could not compile tools/check_c_api.c with '$CC':"
    cat "$TMPD/compile.log"
    exit 1
fi

# ENTRIES is a list of C identifiers, one argument each. Any failure of the
# driver, a crash while loading included, is reported as 1.
"$TMPD/check_c_api" "$LIB" $ENTRIES ramses || exit 1

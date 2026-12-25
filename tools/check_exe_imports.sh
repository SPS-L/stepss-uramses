#!/usr/bin/env bash
# Checks that a Windows executable imports system DLLs only.
#
#   check_exe_imports.sh <executable>
#
# dynsim.exe is started without the MSYS2 bin directory on PATH, so an import of
# libgfortran-5.dll or libopenblas.dll stops it before its first line of code.
# The other gates run in an MSYS2 shell, where those DLLs are found.
set -u

if [ $# -ne 1 ]; then
    echo "usage: $0 <executable>" >&2
    exit 2
fi

EXE="$1"
SYSTEM='^(KERNEL32|KERNELBASE|msvcrt|ADVAPI32|USER32|SHELL32|WS2_32|bcrypt|ntdll|api-ms-win-[a-z0-9-]*)\.dll$'

imports="$(objdump -p "$EXE" | awk '/DLL Name/{print $3}')"
[ -n "$imports" ] || { echo "FAIL: no import table read from $EXE" >&2; exit 1; }

bad="$(printf '%s\n' "$imports" | grep -ivE "$SYSTEM" || true)"
if [ -n "$bad" ]; then
    echo "FAIL: $EXE imports DLLs that are not part of Windows:"
    printf '%s\n' "$bad" | sed 's/^/    /'
    exit 1
fi

echo "OK: $EXE imports system DLLs only"

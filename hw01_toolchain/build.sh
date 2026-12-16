#!/usr/bin/env bash
# Build hello + libmessage.so for AArch64 with a local (e.g. Bootlin) toolchain.
# Usage: ./build.sh            (uses the defaults below)
#        TOOLCHAIN_DIR=/path/to/toolchain ./build.sh
#        CROSS_COMPILE=aarch64-linux-gnu- ./build.sh   (e.g. apt toolchain on PATH)
set -euo pipefail

# Always run from the project directory, wherever the script is called from.
cd "$(dirname "$(readlink -f "$0")")"

TOOLCHAIN_DIR="${TOOLCHAIN_DIR:-$HOME/git/el/m01/aarch64--glibc--stable-2024.05-1}"

if [ -d "$TOOLCHAIN_DIR/bin" ]; then
    export PATH="$TOOLCHAIN_DIR/bin:$PATH"
else
    echo "Note: $TOOLCHAIN_DIR/bin not found, using the compiler already on PATH" >&2
fi

# Pick the prefix: honour an explicit CROSS_COMPILE, else probe known names,
# else derive it from whatever *-gcc the toolchain's bin directory contains
# (Bootlin ships e.g. aarch64-buildroot-linux-gnu-gcc).
if [ -z "${CROSS_COMPILE:-}" ]; then
    for prefix in aarch64-linux- aarch64-linux-gnu- aarch64-buildroot-linux-gnu-; do
        if command -v "${prefix}gcc" >/dev/null 2>&1; then
            CROSS_COMPILE=$prefix
            break
        fi
    done
fi
if [ -z "${CROSS_COMPILE:-}" ] && [ -d "$TOOLCHAIN_DIR/bin" ]; then
    for gcc in "$TOOLCHAIN_DIR"/bin/aarch64-*-gcc; do
        [ -x "$gcc" ] || continue
        name=$(basename "$gcc")
        CROSS_COMPILE=${name%gcc}
        break
    done
fi
if [ -z "${CROSS_COMPILE:-}" ] || ! command -v "${CROSS_COMPILE}gcc" >/dev/null 2>&1; then
    echo "Error: no AArch64 gcc found." >&2
    echo "TOOLCHAIN_DIR=$TOOLCHAIN_DIR" >&2
    if [ -d "$TOOLCHAIN_DIR/bin" ]; then
        echo "Compilers in $TOOLCHAIN_DIR/bin:" >&2
        ls "$TOOLCHAIN_DIR/bin" | grep -E 'gcc$' >&2 || echo "  (none)" >&2
    else
        echo "  $TOOLCHAIN_DIR/bin does not exist; set TOOLCHAIN_DIR=/path/to/toolchain" >&2
    fi
    exit 1
fi
export CROSS_COMPILE

printf 'CROSS_COMPILE=%s\n' "$CROSS_COMPILE"
"${CROSS_COMPILE}gcc" --version | head -n 1

make clean
make
make inspect

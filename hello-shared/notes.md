# notes.md — cross-compiled hello + libmessage.so (AArch64)

## Toolchain
- Host: Lubuntu x86_64
- Cross toolchain: Ubuntu gcc-aarch64-linux-gnu, prefix aarch64-linux-gnu-
  (version recorded in build.log); binutils-aarch64-linux-gnu for readelf.

## Build
    export CROSS_COMPILE=aarch64-linux-gnu-
    make clean && make
Full unedited log: build.log (clean build, exit status 0).
Reproduction command list: verify-commands.txt.
file/readelf outputs: verify-output.txt.

## Runtime-loader choice: $ORIGIN rpath
hello is linked with -Wl,-rpath,'$ORIGIN', which embeds DT_RUNPATH=$ORIGIN.
At runtime the loader expands $ORIGIN to the directory containing the
executable, so copying hello and libmessage.so together into any directory
just works. No absolute path from the build host is baked in.
Alternative: LD_LIBRARY_PATH="$PWD" ./hello — works too, but requires the
environment to be set on every run and is easy to forget; that is why I chose
 $ORIGIN.

## Problems solved
- Quoting $ORIGIN correctly in the Makefile: '$$ORIGIN' in the recipe so the
  shell passes the literal $ORIGIN to the linker.
- Hardware checkpoint skipped (no board available), as permitted.

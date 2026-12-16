# Notes — cross-compiled C app and shared library (AArch64)

## Toolchain
- Host: Ubuntu 24.04 x86_64.
- Toolchain: `aarch64-linux-gnu-gcc` 13.3.0 (apt: `gcc-aarch64-linux-gnu`, `binutils-aarch64-linux-gnu`).
- Prefix is chosen through `CROSS_COMPILE`. The Makefile default is `aarch64-linux-` (Bootlin);
  on Ubuntu I export `CROSS_COMPILE=aarch64-linux-gnu-` before running make.

## Build command
    export CROSS_COMPILE=aarch64-linux-gnu-
    make clean && make
Full log: `build.log`. Verification commands: `commands.txt`.
Outputs: `file.txt`, `readelf.txt`.

## Answers
**Which option produces position-independent code, and why?**
`-fPIC`. A shared library is mapped at a different address in every process (and
with ASLR, on every run), so its code cannot contain absolute addresses fixed at
link time. PIC uses PC-relative addressing and the GOT/PLT so the same code pages
work at any load address and can be shared between processes.

**Why does compiling on the PC not mean it runs on the PC?**
The compiler targets AArch64, so the output contains ARM64 machine code in an ELF
file whose header says `EM_AARCH64`. An x86_64 CPU cannot execute those instructions,
and the kernel refuses the binary ("Exec format error"). It also asks for the
AArch64 loader `/lib/ld-linux-aarch64.so.1` and an AArch64 libc, which the PC lacks.

## Dynamic linkage findings (see readelf.txt)
- `NEEDED` entry for the library: `Shared library: [libmessage.so]` in `hello`
  (plus `libc.so.6`). The name comes from the library's SONAME, set with `-Wl,-soname,libmessage.so`.
- `print_message`: **undefined** (`UND`) in `hello`'s dynamic symbol table;
  **defined** (section index 11, a `FUNC`) in `libmessage.so`.
- C output routine: `message.c` calls `puts` (GCC turns `puts("...")` into it);
  it is `UND puts@GLIBC_2.17` in `libmessage.so`, supplied at runtime by `libc.so.6`
  (the C library, which `libmessage.so` also lists as NEEDED).

## Runtime loader choice: `$ORIGIN` RUNPATH
Linking with `-L. -lmessage` only lets the *linker* find the library at build time.
At run time the dynamic loader (`/lib/ld-linux-aarch64.so.1`) has its own search order.
I link with `-Wl,-rpath,'$ORIGIN'`, which records `RUNPATH: [$ORIGIN]` in `hello`.
`$ORIGIN` is expanded by the loader to the directory containing the executable, so
`hello` and `libmessage.so` work when copied together to any directory, with no
absolute host path baked in and no environment setup. I preferred this over
`LD_LIBRARY_PATH` because it needs nothing from the user's shell and cannot be
forgotten. (Fallback if needed: `LD_LIBRARY_PATH=. ./hello`.)
Note the `$$ORIGIN` escape in the Makefile (make turns it into `$ORIGIN`) and the
single quotes so the shell does not expand it.

## Problems solved
- Make would have expanded `$ORIGIN` as a variable: escaped as `$$ORIGIN`.
- Header changes: each object lists `message.h` as a prerequisite, so editing it rebuilds both objects.
- `make clean` removes `hello`, `libmessage.so` and the `.o` files; `make inspect` runs `file` and `readelf -d`.

## Optional hardware run
Not performed (no ARM64 board, and QEMU was not to be used). The commands are
listed in `commands.txt` in the clearly marked optional section.

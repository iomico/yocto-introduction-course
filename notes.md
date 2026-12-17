# Build Notes – Cross-Compiled C Application

## Toolchain

I built the project with the `aarch64-linux-gnu-` cross-compilation toolchain, using GCC 15.2.0 on an Ubuntu x86_64 host.

The target is AArch64 (64-bit ARM), which is suitable for a Raspberry Pi 4 running 64-bit Linux.

## Build

I selected the cross-compiler with:

```bash
CROSS_COMPILE=aarch64-linux-gnu-
```


The build produced:

- `hello`: the application executable
- `libmessage.so`: the shared library containing `print_message()`

The `message.c` source was compiled with `-fPIC`, as shared-library code must be position-independent. The resulting object file was linked into `libmessage.so` with `-shared`.

The application was linked against the library using `-L.` to set the library search directory and `-lmessage` to select `libmessage.so`.

## Verification

I ran `file` on both outputs:

```text
hello: ELF 64-bit LSB pie executable, ARM aarch64, dynamically linked,
interpreter /lib/ld-linux-aarch64.so.1

libmessage.so: ELF 64-bit LSB shared object, ARM aarch64, dynamically linked
```

This confirmed that both files were compiled for ARM AArch64.

I also used `readelf` to inspect their dynamic dependencies and symbols.

### Dynamic dependencies

The dynamic section of `hello` includes:

```text
NEEDED  libmessage.so
NEEDED  libc.so.6
RUNPATH $ORIGIN
```

The first entry shows that `hello` depends on `libmessage.so`. The second entry shows its dependency on the C library.

### Function symbols

In `hello`, `print_message` is listed as undefined:

```text
6: 0000000000000000  FUNC  GLOBAL  UND  print_message
```

This means that the executable references `print_message`, but does not contain its implementation.

The symbol is defined in `libmessage.so`:

```text
8: 00000000000005e8  FUNC  GLOBAL  DEFAULT 11  print_message
```

### C library dependency

`libmessage.so` has a dependency on `libc.so.6`, which provides the `printf()` function used in `message.c`.

## Runtime library search path

I added `$ORIGIN` as the executable's runtime search path: got to know why $$ is rrquired

```makefile
-Wl,-rpath,'$$ORIGIN'
```

The `readelf` output confirmed this setting:

```text
RUNPATH $ORIGIN
```

The loader will therefore look for `libmessage.so` in the same directory as `hello`. Both files can be copied together to an ARM64 Linux machine without setting `LD_LIBRARY_PATH`.
Its just matter of easinees for me ..i embedded runtime path for ease of future testing 

## Reproducible Commands

Run these commands from `01-toolchain/hello-shared/`:

```bash
export CROSS_COMPILE=aarch64-linux-gnu-
make clean
make
file hello
file libmessage.so
aarch64-linux-gnu-readelf -d hello
aarch64-linux-gnu-readelf -Ws hello
aarch64-linux-gnu-readelf -Ws libmessage.so
aarch64-linux-gnu-readelf -d libmessage.so
aarch64-linux-gnu-readelf -d hello | grep -E 'RUNPATH|RPATH'
```

## Submission Checklist

| # | Deliverable | Status |
|---:|---|---|
| 1 | [main.c](01-toolchain/hello-shared/main.c), [message.c](01-toolchain/hello-shared/message.c), [message.h](01-toolchain/hello-shared/message.h), and [Makefile](01-toolchain/hello-shared/Makefile) | Complete |
| 2 | Cross-compiled [hello](01-toolchain/hello-shared/hello) and [libmessage.so](01-toolchain/hello-shared/libmessage.so) | Complete |
| 3 | `file` output for both artifacts | Complete; see [submission.log](01-toolchain/hello-shared/submission.log) |
| 4 | `readelf` output for dependencies, symbols, and runtime search path | Complete; see [submission.log](01-toolchain/hello-shared/submission.log) |
| 5 | [build.log](01-toolchain/hello-shared/build.log) from a clean build | Complete |
| 6 | Ordered CLI commands to reproduce the build and verification | Complete |
| 7 | Short notes describing the toolchain and runtime-loader choice | Complete; see [notes.md](notes.md) |
| 8 | Optional target command and output | Not required |

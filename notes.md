# Cross-Compiled C Application and Shared Library

## Toolchain

- Host OS: Ubuntu 24.04 LTS (x86_64).
- Target architecture: AArch64 Linux (ARM64).
- Toolchain: Bootlin AArch64 glibc stable 2024.05-1.
- GCC version: 13.3.0.
- Binutils version: 2.41.
- Cross-compilation prefix: `aarch64-linux-`.

## Project Description

The project consists of a simple C application and a shared library.

The executable `hello` calls the function `print_message()`, implemented in `libmessage.so`.

The function prints:

`Hello from a shared library!`

## Build Instructions

The project is built using GNU Make.

Commands:

```bash
export CROSS_COMPILE=aarch64-linux-
make clean
make
```

## Position Independent Code

The `-fPIC` compiler option is used when compiling `message.c`.

It generates position-independent code, allowing the shared library to be loaded at different memory addresses.

## Dynamic Linking

The executable links against `libmessage.so` using `-L.` and `-lmessage`.

The symbol `print_message` is undefined in the executable and defined in the shared library.

The shared library depends on `libc.so.6`, which provides the `printf()` function.

## Runtime Dynamic Loader

The executable uses `$ORIGIN` as its RUNPATH.

This allows the dynamic loader to locate `libmessage.so` in the same directory as the executable.

No absolute host paths are embedded in the runtime search path.

## Problems Solved

The initial compiler prefix was incorrect.

The Bootlin toolchain uses `aarch64-linux-`, whereas the Ubuntu GNU toolchain uses `aarch64-linux-gnu-`.

The correct Bootlin toolchain was downloaded, extracted, and added to PATH.

## Hardware Execution

Not performed.

The assignment requirements are satisfied through cross-compilation and host-side ELF inspection.


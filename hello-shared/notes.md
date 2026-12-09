
# Lecture 1 - Cross-Compiled C Application and Shared Library

## 1. Development Environment

- Host OS: Ubuntu 22.04 x86_64
- Target architecture: AArch64 Linux
- Cross compiler: aarch64-linux-gcc
- Build system:  Bootlin toolchain Make
- ELF inspection: AArch64 binutils readelf

## 2. Project Files

- main.c: Application entry point
- message.h: Shared library function declaration
- message.c: Shared library implementation
- Makefile: Cross-compilation and linking rules

## 3. Build Command

export CROSS_COMPILE=aarch64-linux-
make clean
make

## 4. Position Independent Code

The -fPIC compiler option generates position-independent code.
It allows shared library code to be loaded at different virtual
memory addresses.

## 5. Dynamic Linking

The executable hello has a NEEDED dependency on libmessage.so.

The print_message symbol is undefined in hello and defined in
libmessage.so.

The shared library uses puts(), which is provided by libc.so.6.

## 6. Runtime Library Search

The executable uses:

-Wl,-rpath,'$ORIGIN'

$ORIGIN allows the dynamic loader to locate libmessage.so in
the same directory as the executable.

No absolute development-host library path is required.

## 7. Architecture Verification

The file command confirms:

- hello: ELF 64-bit AArch64 executable
- libmessage.so: ELF 64-bit AArch64 shared object

## 8. Execution

Execution on physical ARM64 hardware was not performed.
The assignment's required host-side cross-compilation and
ELF verification are sufficient.

## 9. Conclusion

Successfully created an AArch64 C application and shared
library using GNU Make and an AArch64 cross-compilation
toolchain. Verified the architecture, dynamic dependencies,
symbols and runtime library search path using readelf.


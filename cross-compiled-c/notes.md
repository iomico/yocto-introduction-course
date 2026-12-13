# Cross-Compiled C Application and Shared Library

## 1. Project Overview

This project demonstrates how to build a C application and a shared library for an AArch64 Linux system using a cross-compilation toolchain.

The application and shared library are built on a host computer running Ubuntu under WSL on Windows. The target architecture is AArch64 (64-bit ARM), suitable for devices such as the Raspberry Pi 4 running a 64-bit Linux operating system.

The application calls a function named `print_message()` from the shared library. The library prints:

```text
Hello from a shared library!
```

## 2. Toolchain

The project uses the GNU AArch64 cross-compilation toolchain.

Compiler prefix:

```text
aarch64-linux-gnu-
```

Compiler:

```text
aarch64-linux-gnu-gcc
```

Supporting tools:

- `make` – automates the build process.
- `file` – identifies the architecture and format of generated files.
- `aarch64-linux-gnu-readelf` – inspects ELF binaries and shared-library information.

The cross-compiler generates AArch64 Linux binaries even though the build is performed on a Windows computer using Ubuntu under WSL.

## 3. Target Architecture

The target architecture is:

```text
AArch64 (ARM 64-bit)
```

The generated executable (`hello`) and shared library (`libmessage.so`) are ELF files intended for a 64-bit ARM Linux system.

The `file` command is used to verify the architecture of both generated files.

## 4. Position Independent Code (-fPIC)

The `-fPIC` compiler option means Position Independent Code.

It allows compiled code to execute correctly regardless of where the shared library is loaded into memory.

This is important for shared libraries because the Linux dynamic loader may load a library at different memory addresses.

The library source file `message.c` is compiled using:

```bash
aarch64-linux-gnu-gcc -Wall -Wextra -fPIC -c message.c -o message.o
```

This produces the position-independent object file `message.o`.

## 5. Shared Library Linking

The shared library is generated from `message.o` using:

```bash
aarch64-linux-gnu-gcc -shared -o libmessage.so message.o
```

The `-shared` option instructs the compiler driver to create a shared library.

The application is linked against this library using:

```bash
aarch64-linux-gnu-gcc -Wall -Wextra main.c -L. -lmessage -Wl,-rpath,'$ORIGIN' -o hello
```

Explanation:

- `-L.` tells the linker to search the current directory for libraries.
- `-lmessage` links against `libmessage.so`.
- `-o hello` names the generated executable.
- The application links to the shared library instead of compiling `message.c` directly into the executable.

## 6. Runtime Library Search Path ($ORIGIN)

The executable uses `$ORIGIN` as its runtime library search path.

`$ORIGIN` is a special dynamic-linker variable representing the directory containing the executable.

The Makefile uses:

```make
-Wl,-rpath,'$$ORIGIN'
```

The double dollar sign is required by Make so that the linker receives the literal `$ORIGIN`.

This allows the executable to locate `libmessage.so` when both files are placed in the same directory.

## 7. ELF Inspection

The following commands are used to inspect the generated files:

```bash
file hello
file libmessage.so
aarch64-linux-gnu-readelf -d hello
aarch64-linux-gnu-readelf -Ws hello
aarch64-linux-gnu-readelf -Ws libmessage.so
aarch64-linux-gnu-readelf -d libmessage.so
```

Expected inspection results:

- `hello` is an ELF 64-bit executable for AArch64.
- `libmessage.so` is an ELF 64-bit shared object for AArch64.
- The executable has a dynamic dependency on `libmessage.so`.
- The executable has an undefined reference to `print_message`, which is provided by the shared library.
- The shared library defines the `print_message` function.
- The executable contains a runtime search path using `$ORIGIN`.

The actual command outputs are recorded in `architecture.txt` and `elf-inspection.txt`.

## 8. Build and Verification Summary

The project is built using the Makefile with the AArch64 cross-compiler.

The build process generates:

- `hello` – the AArch64 application executable.
- `message.o` – the position-independent object file.
- `libmessage.so` – the AArch64 shared library.

The build is verified using `file` and `readelf`.

The application is intended to run on an AArch64 Linux target. Execution on physical hardware or an emulator is not required for this cross-compilation exercise.

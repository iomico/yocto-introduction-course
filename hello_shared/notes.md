# Project Notes

## 1. Toolchain

- **Host machine:** Ubuntu (x86-64).
- **Target architecture:** AArch64 (ARM64) Linux.
- **Toolchain:** Bootlin AArch64 cross-compilation toolchain.
- **Compiler:** `aarch64-linux-gcc`.
- **ELF inspection tool:** `aarch64-linux-readelf`.
- **Cross-compilation prefix:** `aarch64-linux-`.

The cross-compiler generates AArch64 executables and shared libraries on the x86-64 host machine.

## 2. Build Instructions

To clean previous build files and compile the project:

```bash
make clean
make
```

To inspect the generated executable and shared library:

```bash
make inspect
```

The generated files are:

- `hello`: the main executable.
- `libmessage.so`: the shared library.
- `main.o`: the main object file.
- `message.o`: the shared-library object file.

## 3. Position-Independent Code (PIC)

**Question:** Which compiler option produces position-independent code, and why is it used for shared-library objects?

**Answer:**

The GCC option `-fPIC` generates Position Independent Code.

It is used when compiling shared-library objects because shared libraries can be loaded at different memory addresses. Position-independent code allows the library to execute correctly regardless of its loading address.

In this project, `-fPIC` is used when compiling `message.c`:

```bash
aarch64-linux-gcc -fPIC -c message.c -o message.o
```

## 4. Runtime Dynamic Library Loading

The executable is linked against `libmessage.so` using:

```makefile
-L. -lmessage -Wl,-rpath,'$$ORIGIN'
```

The runtime-loader choice is `$ORIGIN`.

`$ORIGIN` represents the directory containing the executable. This allows the dynamic loader to find `libmessage.so` in the same directory as `hello`, without requiring an absolute library path.

This makes the executable easier to move between compatible AArch64 Linux systems, provided the required system libraries are available.

To inspect the runtime search path:

```bash
aarch64-linux-readelf -d hello | grep -E 'RUNPATH|RPATH'
```

## 5. ELF Inspection Results

### 5.1 Shared-library dependencies

Command:

```bash
aarch64-linux-readelf -d hello | grep NEEDED
```

Result:

```text
 0x0000000000000001 (NEEDED)             Shared library: [libmessage.so]
 0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
```

**Explanation:**

The executable depends on two shared libraries:

- `libmessage.so`: the shared library created for this project.
- `libc.so.6`: the standard C library.

### 5.2 print_message symbol in the executable

Command:

```bash
aarch64-linux-readelf -Ws hello | grep print_message
```

Result:

```text
6: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND print_message
82: 0000000000000000    0 FUNC    GLOBAL DEFAULT  UND print_message
```

**Explanation:**

`UND` means undefined.

The executable calls `print_message()`, but its implementation is not contained in `hello`. The function is provided by `libmessage.so`.

### 5.3 print_message symbol in the shared library

Command:

```bash
aarch64-linux-readelf -Ws libmessage.so | grep print_message
```

Result:

```text
 8: 00000000000005d0    12 FUNC    GLOBAL DEFAULT   11 print_message
69: 00000000000005d0    12 FUNC    GLOBAL DEFAULT   11 print_message
```

**Explanation:**

The symbol is defined in `libmessage.so`.

The section index `11` indicates that the function is defined in a section of the shared library.

The two occurrences in the output correspond to the dynamic symbol table and the regular symbol table.

### 5.4 Library providing the C output routine

Command:

```bash
aarch64-linux-readelf -d libmessage.so
```

Relevant result:

```text
0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
0x000000000000000e (SONAME)             Library soname: [libmessage.so]

```

**Explanation:**

`libmessage.so` depends on `libc.so.6`.

The standard C library provides the `printf()` function used to display messages.

The SONAME identifies the shared library as `libmessage.so`.

## 6. Problems Solved and Important Observations

- Configured the Bootlin AArch64 cross-compilation toolchain.
- Compiled the source files for the AArch64 architecture on an x86-64 host.
- Generated a shared library using the `-shared` linker option.
- Used `-fPIC` to generate position-independent code for the shared library.
- Linked the executable against `libmessage.so`.
- Configured `$ORIGIN` as the runtime library search path.
- Inspected ELF dependencies and symbols using `aarch64-linux-readelf`.
- Identified the difference between an undefined symbol in the executable and its definition in the shared library.






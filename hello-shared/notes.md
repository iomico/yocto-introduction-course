# Toolchain and build commands.
Bootlin cross compiler `bin` directory is exported in the `.bashrc` file therefore `CROSS_COMPILE ?= aarch64-linux-` is sufficient.

## aarch64-linux-gcc

### `-fPIC` (Position Independent Code)
As per https://gcc.gnu.org/onlinedocs/gcc-15.3.0/gcc/Code-Gen-Options.html#index-fPIC

> If supported for the target machine, emit position-independent code, suitable for **dynamic linking** and avoiding any limit on the size of the global offset table. This option makes a difference on AArch64, m68k, PowerPC and SPARC.
> 
> Position-independent code requires special support, and therefore works only on certain machines.
> 
> When this flag is set, the macros __pic__ and __PIC__ are defined to 2. 

### `-shared`
As per https://gcc.gnu.org/onlinedocs/gcc-15.3.0/gcc/Link-Options.html
> Produce a shared object which can then be linked with other objects to form an executable. Not all systems support this option. For predictable results, you must also specify the same set of options used for compilation (-fpic, -fPIC, or model suboptions) when you specify this linker option.

### `-L.` and `-lmessage`
- `-L.`: search for libraries in the current directory,
- `-lmessage`: link `libmessage.so` library (`lib` and `.so` are automatically added)

### `-Wl,-rpath,'&&ORIGIN'`
Sets the library search path (`RPATH`) in the executable. `$$` passes a literal `$` to the linker, while `$ORIGIN` represents the directory containing the executable. This allows hello to find `libmessage.so` at runtime on a target device, provided both files are in the same directory. 

## aarch64-linux-readelf
Description copied from the output of `aarch64-linux-readelf --help` parameter.

### `-d`
Display the dynamic section (if present).

### `-l` `--program-headers` or `--segments`
Display the program headers.

### `-s` `--syms`
Display the symbol table.

### `-S` `--section-headers`
Display the sections' header.


# Binaries inspect

## Architecture

```bash
$ file hello
hello: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), dynamically linked, interpreter /lib/ld-linux-aarch64.so.1, for GNU/Linux 3.7.0, with debug_info, not stripped
```

```bash
$ file libmessage.so 
libmessage.so: ELF 64-bit LSB shared object, ARM aarch64, version 1 (SYSV), dynamically linked, with debug_info, not stripped
```

## Linked Libraries

```bash
$ aarch64-linux-readelf -d hello | grep NEEDED
 0x0000000000000001 (NEEDED)             Shared library: [libmessage.so]
 0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
```

```bash
$ aarch64-linux-readelf -d libmessage.so | grep NEEDED
 0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
```

## Program Headers (segments loaded into memory)

```bash
$ aarch64-linux-readelf -l hello

Elf file type is DYN (Position-Independent Executable file)
Entry point 0x6c0
There are 9 program headers, starting at offset 64

Program Headers:
  Type           Offset             VirtAddr           PhysAddr
                 FileSiz            MemSiz              Flags  Align
  PHDR           0x0000000000000040 0x0000000000000040 0x0000000000000040
                 0x00000000000001f8 0x00000000000001f8  R      0x8
  INTERP         0x0000000000000238 0x0000000000000238 0x0000000000000238
                 0x000000000000001b 0x000000000000001b  R      0x1
      [Requesting program interpreter: /lib/ld-linux-aarch64.so.1]
  LOAD           0x0000000000000000 0x0000000000000000 0x0000000000000000
                 0x00000000000008fc 0x00000000000008fc  R E    0x1000
  LOAD           0x0000000000000d60 0x0000000000001d60 0x0000000000001d60
                 0x00000000000002b0 0x00000000000002b8  RW     0x1000
  DYNAMIC        0x0000000000000d70 0x0000000000001d70 0x0000000000001d70
                 0x0000000000000220 0x0000000000000220  RW     0x8
  NOTE           0x00000000000008dc 0x00000000000008dc 0x00000000000008dc
                 0x0000000000000020 0x0000000000000020  R      0x4
  GNU_EH_FRAME   0x00000000000007f0 0x00000000000007f0 0x00000000000007f0
                 0x000000000000003c 0x000000000000003c  R      0x4
  GNU_STACK      0x0000000000000000 0x0000000000000000 0x0000000000000000
                 0x0000000000000000 0x0000000000000000  RW     0x10
  GNU_RELRO      0x0000000000000d60 0x0000000000001d60 0x0000000000001d60
                 0x00000000000002a0 0x00000000000002a0  R      0x1

 Section to Segment mapping:
  Segment Sections...
   00     
   01     .interp 
   02     .interp .hash .gnu.hash .dynsym .dynstr .gnu.version .gnu.version_r .rela.dyn .rela.plt .init .plt .text .fini .rodata .eh_frame_hdr .eh_frame .note.ABI-tag 
   03     .init_array .fini_array .dynamic .got .data .bss 
   04     .dynamic 
   05     .note.ABI-tag 
   06     .eh_frame_hdr 
   07     
   08     .init_array .fini_array .dynamic .got 
```

```bash
$ aarch64-linux-readelf -l libmessage.so 

Elf file type is DYN (Shared object file)
Entry point 0x0
There are 6 program headers, starting at offset 64

Program Headers:
  Type           Offset             VirtAddr           PhysAddr
                 FileSiz            MemSiz              Flags  Align
  LOAD           0x0000000000000000 0x0000000000000000 0x0000000000000000
                 0x00000000000006f0 0x00000000000006f0  R E    0x1000
  LOAD           0x0000000000000d98 0x0000000000001d98 0x0000000000001d98
                 0x0000000000000270 0x0000000000000278  RW     0x1000
  DYNAMIC        0x0000000000000da8 0x0000000000001da8 0x0000000000001da8
                 0x0000000000000200 0x0000000000000200  RW     0x8
  GNU_EH_FRAME   0x0000000000000628 0x0000000000000628 0x0000000000000628
                 0x0000000000000034 0x0000000000000034  R      0x4
  GNU_STACK      0x0000000000000000 0x0000000000000000 0x0000000000000000
                 0x0000000000000000 0x0000000000000000  RW     0x10
  GNU_RELRO      0x0000000000000d98 0x0000000000001d98 0x0000000000001d98
                 0x0000000000000268 0x0000000000000268  R      0x1

 Section to Segment mapping:
  Segment Sections...
   00     .hash .gnu.hash .dynsym .dynstr .gnu.version .gnu.version_r .rela.dyn .rela.plt .init .plt .text .fini .rodata .eh_frame_hdr .eh_frame 
   01     .init_array .fini_array .dynamic .got .data .bss 
   02     .dynamic 
   03     .eh_frame_hdr 
   04     
   05     .init_array .fini_array .dynamic .got
```

### Observations
1. `INTERP` - ARM64 dynamic linker `/lib/ld-linux-aarch64.so.1` that should be present in the target device. The `sysroot` tells the compiler which libraries, header files, and system files are available on the target device, See `<toolchain_dir>/aarch64--glibc--stable-2026.08-1/aarch64-buildroot-linux-gnu/sysroot/lib`.

## Symbols and Size

```bash
$ aarch64-linux-readelf -s hello | grep -E "main|printf|puts"
    48: 0000000000000000     0 FILE    LOCAL  DEFAULT  ABS main.c
    92: 0000000000000680    24 FUNC    GLOBAL DEFAULT   12 main
```

```bash
$ aarch64-linux-readelf -s libmessage.so | grep -E "main|printf|puts"
     6: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND puts@GLIBC_2.17 (2)
    71: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND puts@GLIBC_2.17
```

```bash
$ aarch64-linux-readelf -S hello
There are 35 section headers, starting at offset 0x1f98:

Section Headers:
  [Nr] Name              Type             Address           Offset
       Size              EntSize          Flags  Link  Info  Align
  [ 0]                   NULL             0000000000000000  00000000
       0000000000000000  0000000000000000           0     0     0
  [ 1] .interp           PROGBITS         0000000000000238  00000238
       000000000000001b  0000000000000000   A       0     0     1
  [ 2] .hash             HASH             0000000000000258  00000258
       000000000000003c  0000000000000004   A       4     0     8
  [ 3] .gnu.hash         GNU_HASH         0000000000000298  00000298
       000000000000001c  0000000000000000   A       4     0     8
  [ 4] .dynsym           DYNSYM           00000000000002b8  000002b8
       00000000000000f0  0000000000000018   A       5     3     8
  [ 5] .dynstr           STRTAB           00000000000003a8  000003a8
       00000000000000b1  0000000000000000   A       0     0     1
  [ 6] .gnu.version      VERSYM           000000000000045a  0000045a
       0000000000000014  0000000000000002   A       4     0     2
  [ 7] .gnu.version_r    VERNEED          0000000000000470  00000470
       0000000000000030  0000000000000000   A       5     1     8
  [ 8] .rela.dyn         RELA             00000000000004a0  000004a0
       00000000000000c0  0000000000000018   A       4     0     8
  [ 9] .rela.plt         RELA             0000000000000560  00000560
       0000000000000078  0000000000000018  AI       4    21     8
  [10] .init             PROGBITS         00000000000005d8  000005d8
       000000000000001c  0000000000000000  AX       0     0     4
  [11] .plt              PROGBITS         0000000000000600  00000600
       0000000000000070  0000000000000000  AX       0     0     16
  [12] .text             PROGBITS         0000000000000680  00000680
       0000000000000154  0000000000000000  AX       0     0     64
  [13] .fini             PROGBITS         00000000000007d4  000007d4
       0000000000000018  0000000000000000  AX       0     0     4
  [14] .rodata           PROGBITS         00000000000007ec  000007ec
       0000000000000004  0000000000000004  AM       0     0     4
  [15] .eh_frame_hdr     PROGBITS         00000000000007f0  000007f0
       000000000000003c  0000000000000000   A       0     0     4
  [16] .eh_frame         PROGBITS         0000000000000830  00000830
       00000000000000ac  0000000000000000   A       0     0     8
  [17] .note.ABI-tag     NOTE             00000000000008dc  000008dc
       0000000000000020  0000000000000000   A       0     0     4
  [18] .init_array       INIT_ARRAY       0000000000001d60  00000d60
       0000000000000008  0000000000000008  WA       0     0     8
  [19] .fini_array       FINI_ARRAY       0000000000001d68  00000d68
       0000000000000008  0000000000000008  WA       0     0     8
  [20] .dynamic          DYNAMIC          0000000000001d70  00000d70
       0000000000000220  0000000000000010  WA       5     0     8
  [21] .got              PROGBITS         0000000000001f90  00000f90
       0000000000000070  0000000000000008  WA       0     0     8
  [22] .data             PROGBITS         0000000000002000  00001000
       0000000000000010  0000000000000000  WA       0     0     8
  [23] .bss              NOBITS           0000000000002010  00001010
       0000000000000008  0000000000000000  WA       0     0     1
  [24] .comment          PROGBITS         0000000000000000  00001010
       000000000000002f  0000000000000001  MS       0     0     1
  [25] .debug_aranges    PROGBITS         0000000000000000  0000103f
       0000000000000030  0000000000000000           0     0     1
  [26] .debug_info       PROGBITS         0000000000000000  0000106f
       00000000000000b1  0000000000000000           0     0     1
  [27] .debug_abbrev     PROGBITS         0000000000000000  00001120
       0000000000000067  0000000000000000           0     0     1
  [28] .debug_line       PROGBITS         0000000000000000  00001187
       000000000000005e  0000000000000000           0     0     1
  [29] .debug_str        PROGBITS         0000000000000000  000011e5
       00000000000000c4  0000000000000001  MS       0     0     1
  [30] .debug_line_str   PROGBITS         0000000000000000  000012a9
       000000000000004c  0000000000000001  MS       0     0     1
  [31] .debug_rnglists   PROGBITS         0000000000000000  000012f5
       0000000000000017  0000000000000000           0     0     1
  [32] .symtab           SYMTAB           0000000000000000  00001310
       0000000000000900  0000000000000018          33    73     8
  [33] .strtab           STRTAB           0000000000000000  00001c10
       000000000000023d  0000000000000000           0     0     1
  [34] .shstrtab         STRTAB           0000000000000000  00001e4d
       0000000000000147  0000000000000000           0     0     1
Key to Flags:
  W (write), A (alloc), X (execute), M (merge), S (strings), I (info),
  L (link order), O (extra OS processing required), G (group), T (TLS),
  C (compressed), x (unknown), o (OS specific), E (exclude),
  D (mbind), p (processor specific)

```

### Observations
1. There are no `printf` or `puts` functions references in the `hello` because `main.c` doesn't call it directly.
2. There are two entires with the `puts` function in the `libmessage.so` becuase there are two symbole tables i.e. `.dynsym` and `.symtab`.
3. `puts` is marked as UND (undefined) because its implementation is provided in the `glibc` library.
4. `main` symbol is defined in the section 12th (`aarch64-linux-readelf -s hello | grep -E "main|printf|puts"`) which can be checked against output of the `aarch64-linux-readelf -S hello` command.

# Execution on target platform (Raspberry PI 4B)

## Copy from the host to the target
```bash
# On Host machine (hidden IP address)
$ scp -r /home/<user>/repos/yocto-introduction-course/hello-shared/ <user_target>@192.168.XX.XXX:/home/<user_target>/repos
```

## Dynamic linker check
```bash
# On Target machine
$ ls -Al /lib/ | grep ld-linux-aarch64.so.1
lrwxrwxrwx  1 root root      39 Nov 27 19:19 ld-linux-aarch64.so.1 -> aarch64-linux-gnu/ld-linux-aarch64.so.1
```

## Execution output
```bash
# On Target machine
$ cd ~/repos/hello-shared
$ ./hello 
Hello from a shared library!
```

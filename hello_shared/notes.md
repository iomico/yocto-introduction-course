
add a short notes about : notes.md: toolchain used, build command, runtime-loader choice, and any problems solved



Question: Which compiler option produces position-independent code, and why is it used for shared-library objects?

Answer:

The GCC compiler option -fPIC (Position Independent Code) generates machine code that can execute correctly regardless of its loading address in memory.

It is used when compiling shared-library objects because shared libraries (.so) can be loaded at different memory addresses in different processes.



Question: Why does successfully compiling on your Linux PC not imply that the resulting program can run on that PC?

Answer:

Because we are using cross-compilation. The compiler (aarch64-linux-gcc) generates an executable for the ARM64 architecture, while my Linux PC uses the x86-64 architecture.

Although compilation can be performed successfully on my PC, the resulting executable is not compatible with its processor architecture and cannot normally run directly on it.

To execute the program, we need an ARM64 Linux system or an appropriate emulator.




aarch64-linux-readelf -d hello | grep NEEDED
 0x0000000000000001 (NEEDED)             Shared library: [libmessage.so]
 0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]



aarch64-linux-readelf -Ws hello | grep print_message
     6: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND print_message
    82: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND print_message


aarch64-linux-readelf -Ws libmessage.so | grep print_message
     8: 00000000000005d0    12 FUNC    GLOBAL DEFAULT   11 print_message
    69: 00000000000005d0    12 FUNC    GLOBAL DEFAULT   11 print_message


aarch64-linux-readelf -d libmessage.so

Dynamic section at offset 0xda8 contains 28 entries:
  Tag        Type                         Name/Value
 0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
 0x000000000000000e (SONAME)             Library soname: [libmessage.so]
 0x000000000000000c (INIT)               0x478
 0x000000000000000d (FINI)               0x5dc
 0x0000000000000019 (INIT_ARRAY)         0x1d98
 0x000000000000001b (INIT_ARRAYSZ)       8 (bytes)
 0x000000000000001a (FINI_ARRAY)         0x1da0
 0x000000000000001c (FINI_ARRAYSZ)       8 (bytes)
 0x0000000000000004 (HASH)               0x190
 0x000000006ffffef5 (GNU_HASH)           0x1c8
 0x0000000000000005 (STRTAB)             0x2c8
 0x0000000000000006 (SYMTAB)             0x1f0
 0x000000000000000a (STRSZ)              141 (bytes)
 0x000000000000000b (SYMENT)             24 (bytes)
 0x0000000000000003 (PLTGOT)             0x1fa8
 0x0000000000000002 (PLTRELSZ)           72 (bytes)
 0x0000000000000014 (PLTREL)             RELA
 0x0000000000000017 (JMPREL)             0x430
 0x0000000000000007 (RELA)               0x388
 0x0000000000000008 (RELASZ)             168 (bytes)
 0x0000000000000009 (RELAENT)            24 (bytes)
 0x0000000000000018 (BIND_NOW)           
 0x000000006ffffffb (FLAGS_1)            Flags: NOW
 0x000000006ffffffe (VERNEED)            0x368
 0x000000006fffffff (VERNEEDNUM)         1
 0x000000006ffffff0 (VERSYM)             0x356
 0x000000006ffffff9 (RELACOUNT)          3
 0x0000000000000000 (NULL)               0x0






    








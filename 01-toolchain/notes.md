#Answers for all 4 Qeustions regarding inspecting the dynamic linkeage 

1. According to the output when running: 
                aarch64-linux-readelf -d hello 
   we get the line: 
                0x0000000000000001 (NEEDED)             Shared library: [libmessage.so]
   which tells us that hello needs limessage.so so that it can ran separately form libc.so. 6

2. print_message is undefined in hello as we can see when we run: 
                aarch64-linux-nm -D hello 
   we get this line:  
                U print_message 
   meaning print_message is undefined but it is defined in libmessage.so as we can see when we run:                 
                aarch64-linux-nm _D libmessage.so 
   we the line:  
                00000000000005d0 T print_message

3. The library who supplies the C output routine used by message.c is the libc.so.6 and we know that because when we run: 
                aarch64-linux-readelf -d libmessage.so 
   we get the line: 
                0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
   which indicates that libmessage.so needs libc.so.6 standard library and also when we run: 
                aarch64-linux-readelf -s libmessage.so 
   we see that prinf is undefined as you can see in the output below:
                66: 0000000000000000     0 FUNC    GLOBAL DEFAULT  UND printf@GLIBC_2.17 
   which means it is defined in run time.

4. The way it finds it is seen in the REPATH line when we run: 
                aarch64-linux-readelf -d hello 
   and we get the line:
                0x000000000000000f (RPATH)              Library rpath: [.]
   but “.” works only when we are in the working directory which will require us to cd to the folder first but after modifying it so that the path is not resolved relative to the worki   ng directory but relative to the binary’s own folder we get: 
                0x000000000000000f (RPATH)              Library rpath: [$ORIGIN] 

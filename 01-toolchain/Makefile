CC = aarch64-linux-gcc
CFLAGS = -O2 -Wall 
OBJ = -c -fPIC
LIB = -shared
COMP = -L. -lmessage -Wl,-rpath,'$$ORIGIN' 

hello: main.c message.h libmessage.so
	$(CC) $(CFLAGS) main.c $(COMP) -o hello

libmessage.so: message.o
	$(CC) $(CFLAGS) $(LIB) message.o -o libmessage.so

message.o: message.c message.h
	$(CC) $(CFLAGS) $(OBJ) message.c -o message.o

.PHONY: clean
clean:
	rm -rf *.o *.so hello 
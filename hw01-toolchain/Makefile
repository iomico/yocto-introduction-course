CROSS_COMPILE ?= aarch64-linux-gnu-
CC = $(CROSS_COMPILE)gcc
CFLAGS = -Wall -Wextra -O2

TARGET = hello 
LIB = libmessage.so

all: $(TARGET)

#compiling message.c to object file
message.o: message.c message.h
	$(CC) $(CFLAGS) -fPIC -c message.c -o message.o

# Link the object file to shared library

$(LIB): message.o
	$(CC) -shared -o $(LIB) message.o

#compiling main.c to object file
main.o: main.c message.h
	$(CC) $() -c main.c -o main.o

# Link main.o agaist libmessage.so to create the final executable
$(TARGET): main.o $(LIB)
	$(CC) main.o -L. -lmessage -Wl,-rpath,'$$ORIGIN' -o $(TARGET)

clean:
	rm -f $(TARGET) $(LIB) *.o

.PHONY: all clean

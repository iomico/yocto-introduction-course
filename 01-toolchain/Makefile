# Cross-compilation toolchain
CROSS_COMPILE ?= aarch64-linux-

CC = $(CROSS_COMPILE)gcc

# Compiler options
CFLAGS = -Wall -Wextra -Wpedantic -O2 
CPPFLAGS = -I.

# Build targets
TARGET = hello
LIBRARY = libmessage.so

OBJECTS = main.o message.o

.PHONY: all clean inspect

all: $(TARGET) $(LIBRARY)

# Compile message.c with position-independent code
message.o: message.c message.h
	$(CC) $(CPPFLAGS) $(CFLAGS) -fPIC -c message.c -o message.o

# Create shared library
$(LIBRARY): message.o
	$(CC) -shared -Wl,-soname,$(LIBRARY) -o $(LIBRARY) message.o

# Compile application source
main.o: main.c message.h
	$(CC) $(CPPFLAGS) $(CFLAGS) -c main.c -o main.o

# Link application against shared library
$(TARGET): main.o $(LIBRARY)
	$(CC) -o $(TARGET) main.o -L. -lmessage -Wl,-rpath,'$$ORIGIN'

inspect: all
	file $(TARGET) $(LIBRARY)
	$(READELF) -d $(TARGET)


# Remove generated files
clean:
	rm -f $(TARGET) $(LIBRARY) $(OBJECTS)


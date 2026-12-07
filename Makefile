CROSS_COMPILE ?= aarch64-linux-gnu-

CC = $(CROSS_COMPILE)gcc

CFLAGS = -Wall -Wextra -O2

LDFLAGS = -Wl,-rpath,'$$ORIGIN'

TARGET = hello
LIBRARY = libmessage.so

all: $(TARGET) $(LIBRARY)

# Compile the shared library object
message.o: message.c message.h
	$(CC) $(CFLAGS) -fPIC -c message.c -o message.o

# Create the shared library
$(LIBRARY): message.o
	$(CC) -shared -Wl,-soname,$(LIBRARY) -o $(LIBRARY) message.o

# Compile the application object
main.o: main.c message.h
	$(CC) $(CFLAGS) -c main.c -o main.o

# Link the application against the shared library
$(TARGET): main.o $(LIBRARY)
	$(CC) main.o -L. -lmessage $(LDFLAGS) -o $(TARGET)

# Remove generated files
clean:
	rm -f $(TARGET) $(LIBRARY) *.o

.PHONY: all clean

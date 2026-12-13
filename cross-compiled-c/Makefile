CROSS_COMPILE ?= aarch64-linux-gnu-

CC = $(CROSS_COMPILE)gcc

CFLAGS = -Wall -Wextra -fPIC

all: hello libmessage.so

message.o: message.c message.h
	$(CC) $(CFLAGS) -c message.c -o message.o

libmessage.so: message.o
	$(CC) -shared -o libmessage.so message.o

hello: main.c message.h libmessage.so
	$(CC) -Wall -Wextra main.c -L. -lmessage \
		-Wl,-rpath,'$$ORIGIN' -o hello

clean:
	rm -f hello libmessage.so message.o

.PHONY: all clean


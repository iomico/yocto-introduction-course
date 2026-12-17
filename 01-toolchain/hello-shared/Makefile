CROSS_COMPILE ?= aarch64-linux-gnu-
CC = $(CROSS_COMPILE)gcc


TARGET = hello
LIBRARY = libmessage.so

all: $(TARGET) $(LIBRARY)


message.o: message.c message.h
	$(CC) -fPIC -c message.c  -o message.o

$(LIBRARY) : message.o
	$(CC) -shared -o $(LIBRARY) message.o

main.o: main.c message.h
	$(CC) -c main.c -o main.o

$(TARGET): main.o libmessage.so
	$(CC) -o $(TARGET) main.o -L. -lmessage -Wl,-rpath,'$$ORIGIN'

clean:
	rm -f  $(TARGET) $(LIBRARY) main.o message.o 


.PHONY: all clean


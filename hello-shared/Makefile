CROSS_COMPILE=aarch64-linux-gcc

.PHONY: all clean
all: hello

libmessage.so: message.c
	${CROSS_COMPILE} -fPIC -shared -o libmessage.so message.c

hello: main.c libmessage.so
	${CROSS_COMPILE} -L. -lmessage -o hello main.c

clean:
	rm -f hello *.so

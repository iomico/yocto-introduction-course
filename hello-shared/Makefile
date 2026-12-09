# Toolchain: leave empty for host gcc, or export e.g.
#   CROSS_COMPILE=aarch64-linux-gnu-   (Ubuntu cross package)
#   CROSS_COMPILE=aarch64-linux-       (Bootlin toolchain)
CROSS_COMPILE ?=
CC := $(CROSS_COMPILE)gcc

CFLAGS := -Wall -Wextra -O2
PIC_CFLAGS := -fPIC          # position-independent code, needed for shared libs
SO_LDFLAGS := -shared -Wl,-soname,libmessage.so
# -L.     : where the linker finds -lmessage at build time
# $ORIGIN : runtime search path relative to the executable's own directory,
#           so no absolute path from the build host is baked in
APP_LDFLAGS := -L. -Wl,-rpath,'$$ORIGIN'
LDLIBS := -lmessage

all: hello libmessage.so

hello: main.o libmessage.so
	$(CC) $(CFLAGS) $(APP_LDFLAGS) -o $@ main.o $(LDLIBS)

libmessage.so: message.o
	$(CC) $(CFLAGS) $(SO_LDFLAGS) -o $@ message.o

main.o: main.c message.h
	$(CC) $(CFLAGS) -c -o $@ main.c

message.o: message.c message.h
	$(CC) $(CFLAGS) $(PIC_CFLAGS) -c -o $@ message.c

clean:
	rm -f hello libmessage.so main.o message.o

.PHONY: all clean


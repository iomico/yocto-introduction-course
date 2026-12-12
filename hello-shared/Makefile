CROSS_COMPILE ?=

CC := $(CROSS_COMPILE)gcc

SRC = .

BUILD_DIR = build

lib_src =  $(SRC)/message.c 
lib_inc = $(SRC)/message.h 

LIB = $(BUILD_DIR)/libmessage.so
MAIN_O = $(BUILD_DIR)/main.o
APP_SRC = $(SRC)/main.c
TARGET = $(BUILD_DIR)/main

.PHONY: all create_dirs

all: create_dirs $(TARGET)

create_dirs:
	mkdir -p $(BUILD_DIR)

$(LIB): $(lib_src) $(lib_inc) | create_dirs
	$(CC) $(lib_src) -o $(LIB) -fPIC -shared

$(MAIN_O): $(APP_SRC) $(lib_inc) | create_dirs
	$(CC) -c $(APP_SRC) -o $(BUILD_DIR)/main.o

$(TARGET): $(MAIN_O) $(LIB) 
	$(CC) $(MAIN_O) -o $(BUILD_DIR)/main -L$(BUILD_DIR) -lmessage -Wl,-rpath,'$$ORIGIN' 

clean:
	rm -rf $(BUILD_DIR)


# Assessment First Steps

### 1. Which statement correctly accesses a struct member through a pointer? 

```c
struct sensor { 
	int id; 
	char name[50]; 
	}; 
struct sensor dev; 
struct sensor *ptr = &dev;
```

```c
ptr->id
```
### 2. What does this code print? 

```c
int arr[5] = {10, 20, 30, 40, 50}; 
int *p = arr; 
p++; 
printf("%d", *p);
```

```c
20
```

### 3. What is the primary purpose of a function pointer? 

```c
typedef int (*callback_fn)(int arg); 
callback_fn my_callback = some_function;
```

It stores the address of a function so it can be called later

### 4. What happens when you dereference a `NULL` pointer? 

```c
int *ptr = NULL; 
int value = *ptr;
```

Undefined behavior (typically a segmentation fault on Linux)

### 5. What is the memory layout concern when designing this struct? 

```c
struct data { 
char a; // 1 byte 
int b; // 4 bytes 
char c; // 1 byte 
};
```

The compiler may add padding between fields for alignment, so the actual size can be larger than 6 bytes

### 6. What is the value of result after macro expansion? 

```c
#define DOUBLE(x) 2 * x 
int result = DOUBLE(5 + 3);
```

```
13
```
### 7. What is the value of result? 

```c
uint8_t val = 0b10101010; uint8_t result = val ^ 0xFF;
```

```c
0b01010101
```
### 8. What do these preprocessor directives do?

```c
#ifdef 
CONFIG_ENABLE_FEATURE // Feature-specific code 
#endif
```

Include the code only if `CONFIG_ENABLE_FEATURE` is defined at compile time

### 9. What do these commands do when run from a project's root directory? 

```sh
cmake -S . -B build cmake --build build
```

  
Configure the project in a separate build directory, then compile it

### 10. What does this CMake line do?

```c
add_executable(app main.c uart.c) target_link_libraries(app PRIVATE pthread)
```

Defines an executable target app from `main.c` and `uart.c` and links it with the `pthread` library

### 11. When cross-compiling for an ARM board, what is the purpose of this option?

```c
cmake -DCMAKE_TOOLCHAIN_FILE=arm-linux.cmake -B build
```

It tells CMake which cross-compiler and `sysroot` to use so binaries are built for the target.

### 12. What is the correct workflow for submitting work via a forked repository?

1. Fork the repo
2. Clone your fork
3. Create a branch
4. Commit your changes
5. Push to your fork
6. Open a Pull Request to the original repo

### 13. What does this command sequence do? 

```sh
git tag -a L1-task1 -m "Lab 1 submission" 
git push origin L1-task1
```

Creates an annotated tag with a message and pushes it to the remote.

### 14. What is the difference between git fetch and git pull?

`git fetch` downloads remote changes; `git pull` downloads them and merges them into your current branch.

### 15. What is the purpose of the first line of this script? 

```sh
#!/bin/bash echo "Hello"
```

It specifies the interpreter used to run the script.

### 16. What does this command do? 

```sh
dmesg | grep -i usb
```

Shows only the kernel log lines that contain "usb" (case-insensitive)

### 17. Where does the output of this command go? 

```sh
make > build.log 2>&1
```

Both standard output and standard error go to `build.log`

### 18. What does this print? 

```sh
ls /nonexistent_dir 
echo $?
```

A non-zero number (the exit status of the failed ls)

### 19. What is the output of this script? 

```sh
BOARD=rpi4 
echo "Target: $BOARD" 'Target: $BOARD'
```

```sh
Target: rpi4 Target: $BOARD
```


### 20. Why is export used here before running make? 

```sh
export ARCH=arm64 
export CROSS_COMPILE=aarch64-linux-gnu- 
make defconfig
```

It makes the variables available to child processes such as make
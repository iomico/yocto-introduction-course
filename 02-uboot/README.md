# Module 02: U-Boot Build from Source

## Objective
Build upstream U-Boot v2024.10 for Raspberry Pi 4 Model B and boot it using an SD card and UART serial console.

## Hardware & Tools
- Raspberry Pi 4 Model B (4 GB)
- 64 GB microSD card
- USB-to-TTL serial adapter
- Ubuntu 24.04
- U-Boot v2024.10
- AArch64 cross-compiler

## Build Configuration

```bash
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

make O=build rpi_arm64_defconfig
make O=build -j$(nproc)
```

## Boot Configuration

SD card: MBR partition table with FAT32 filesystem.

`config.txt`:

```ini
enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt
```

## Verification

Connected to Raspberry Pi through UART at 115200 baud.

Successfully verified using U-Boot commands:

```bash
version
bdinfo
mmc list
mmc dev 1
mmc info
```

## Result

Successfully built and booted **U-Boot v2024.10** on Raspberry Pi 4 Model B. Verified the U-Boot prompt, board information, and SD card detection.

## Artifacts

The `artifacts/` directory contains the U-Boot binary, Device Tree Blob, Raspberry Pi firmware files, overlay, and `config.txt`.
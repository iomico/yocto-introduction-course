# Homework Notes - RPi U-Boot

## Part 1 - Build the Binaries

### Task 1.1 - Clone the source

Clone the U-Boot repository:



**Question:** What is the trade-off between a full clone and a shallow, single-branch clone? When would each matter?
```bash
The core trade-off is speed and disk space versus full commit history and branch flexibility.I did shallow clone or one off compilings


```


### Task 1.2 - Identify your board

Read `doc/board/broadcom/raspberrypi.rst`.

**Architecture:** arm64


**Defconfig name:** rpi_arm64_defconfig


### Task 1.3 - Install the toolchain

Read `doc/build/gcc.rst` and install the cross-compiler for your board architecture.






```bash
Decision: a 32-bit Rpi needs the ARM32 cross toolchain; a 64-bit Rpi needs the ARM64 one. Which does your board need (from Task 1.2)? 
Answer :ARM64 one

```

### Task 1.4 - Configure the build

Apply the `defconfig` with a separate `build/` output directory.

```bash

```

### Task 1.5 - Point the build at the cross-compiler

Set the toolchain prefix and architecture:

```bash
export CROSS_COMPILE=aarch64-linux-gnu-
export ARCH=arm64

```

### Task 1.6 - Build, then collect the outputs

Build U-Boot:

```bash
[21:34:11.438] tio 3.9
[21:34:11.439] Press ctrl-t q to quit
[21:34:11.440] Connected to /dev/ttyUSB0


U-Boot 2026.10 (Dec 23 2026 - 17:10:08 +0530)

DRAM:  3.9 GiB
RPI 4 Model B (0xc03114)
Core:  178 devices, 18 uclasses, devicetree: board
MMC:   mmc@7e300000: 0, mmc@7e340000: 1
Card did not respond to voltage select! : -110
** Bad device specification mmc 0 **
In:    serial,usbkbd
Out:   serial,vidconsole
Err:   serial,vidconsole
Net:   eth0: ethernet@7d580000

PCIe BRCM: link up, 5.0 Gbps x1 (SSC)
starting USB... 
USB DWC2
USB XHCI 1.00
Bus usb@7e980000: 1 USB Device(s) found
Bus xhci_pci: 2 USB Device(s) found
       scanning usb for storage devices... 0 Storage Device(s) found
Hit any key to stop autoboot: 0
Card did not respond to voltage select! : -110
Cannot persist EFI variables without system partition
** Booting bootflow '<NULL>' with efi_mgr
Loading Boot0000 'mmc 1' failed
EFI boot manager: Cannot load any image
Boot failed (err=-14)
Card did not respond to voltage select! : -110
Card did not respond to voltage select! : -110
Card did not respond to voltage select! : -110
Card did not respond to voltage select! : -110
ethernet@7d580000 Waiting for PHY auto negotiation to complete......... TIMEOUT !
bcmgenet: PHY startup failed: -110
ethernet@7d580000 Waiting for PHY auto negotiation to complete......... TIMEOUT !
bcmgenet: PHY startup failed: -110
Could not start ethernet@7d580000
ethernet@7d580000 Waiting for PHY auto negotiation to complete......... TIMEOUT !
bcmgenet: PHY startup failed: -110
ethernet@7d580000 Waiting for PHY auto negotiation to complete......... TIMEOUT !
bcmgenet: PHY startup failed: -110
Could not start ethernet@7d580000
U-Boot> 
U-Boot> 
U-Boot> printenvs
board=rpi
board_name=4 Model B
board_rev=0x11
board_rev_scheme=1
board_revision=0xC03114
boot_targets=mmc usb pxe dhcp
bootcmd=bootflow scan
bootdelay=2
bootm_size=0x20000000
bootp_arch=b
bootp_vci=PXEClient:Arch:0000b:UNDI:003000
cpu=armv8
dhcpuboot=usb start; dhcp u-boot.uimg; bootm
ethact=ethernet@7d580000
ethaddr=dc:a6:32:dd:86:1b
fdt_addr=3af077d0
fdt_addr_r=0x05600000
fdtcontroladdr=3af077d0
fdtfile=broadcom/bcm2711-rpi-4-b.dtb
kernel_addr_r=0x00080000
kernel_comp_addr_r=0x02000000
kernel_comp_size=0x03400000
loadaddr=0x1000000
preboot=pci enum; usb start;
pxefile_addr_r=0x05500000
ramdisk_addr_r=0x05700000
scriptaddr=0x05400000
serial#=1000000086db75ad
soc=bcm283x
stderr=serial,vidconsole
stdin=serial,usbkbd
stdout=serial,vidconsole
usb_ignorelist=0x1050:*,
usbethaddr=dc:a6:32:dd:86:1b
vendor=raspberrypi

Environment size: 849/16380 bytes
U-Boot> <INTERRUPT>
U-Boot> INT

```




**Question:** The DTB filename encodes the model. What is the naming pattern, and what would the file be called for a Raspberry Pi 2 Model B?
```bash
Pattern is <soc-die>-rpi-<generation>-<model>.dtb

```


## Part 2 - Prepare Binaries and Flash the SD Card



### Task 2.2 - Copy the right blobs



**Question:** Which firmware files does the RPi 4 need, and which does it skip? Why are the `start*.elf` and `fixup*.dat` filenames different across models?
```ini
 Raspberry Pi 4 introduced an onboard SPI EEPROM chip to store the first-stage bootloader, its boot partition requirements changed compared to earlier models
 RPI 4 needs - start4.elf ,fixup4.dat device tree dtb and overlay file(and kernel.img)
 bootcode.bin now lives on rpi eeprom itself 
 start and fixup are compiled fro rpi 4 so otheer varinats not a concern

```


### Task 2.3 - Write a minimal config.txt

```ini

enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt


```



### Task 2.4 - Find and format the SD card

I used gparted 



### Task 2.6 - Boot the board

Capture the serial output:

```text
output/log

```



**Did U-Boot reach the `U-Boot>` prompt?** yes


## Important Findings
On a Raspberry Pi, HDMI is actually initialized before U-Boot even starts—by the VideoCore GPU firmware (start*.elf / EEPROM bootloader). U-Boot itself doesn't program the HDMI hardware directly; instead, it just grabs the framebuffer that the Pi firmware already set up


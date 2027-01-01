# Raspberry Pi 4 U-Boot and Linux Boot Findings

## Lesson 3 evidence table

| Item | Value / details |
|---|---|
| Kernel tree | Raspberry Pi Linux vendor/downstream tree |
| Branch | `rpi-6.18.y` |
| Commit | `664804e82` |
| Baseline defconfig | `bcm2711_defconfig` |
| Personal `CONFIG_LOCALVERSION` | `v8-sh` |
| Cross-compile architecture | `ARCH=arm64` |
| Cross-compiler | `aarch64-linux-gnu-` |
| Linux version line | `6.18.71v8-sh+`|
| Kernel build date | December 31, 2026 |
| Compiler line | `aarch64-linux-gnu-gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0` |
| Kernel Image | `/home/shourya/rpi-kernel/linux/arch/arm64/boot/Image` |
| Kernel Image SHA-256 | `efc1c3b0c39c637ec8d57cdb42a02215b3d4682ba4026e1231f5345f570bbc94` |
| Kernel command line | `console=ttyAMA0,115200 console=tty1 rootwait rw` |
| Serial log file | `03-kernel/kernel.log` |
| Machine model | Raspberry Pi 4 Model B Rev 1.4 |
| Final boot result | Kernel boots and ends with a VFS root-filesystem panic |
| Problems and fixes | Mentioned below |

## What worked

U-Boot 2026.10 started successfully on the Raspberry Pi 4 and reached the
`U-Boot>` prompt. The U-Boot binary was built for AArch64, and the Linux kernel
was started with `booti`.

The ARM64 kernel header was valid:

```text
0x00080038: 644d5241
```

This is the `ARMd` magic U-Boot expects for an ARM64 `Image`.


## Latest successful kernel boot log

The kernel now boots far enough to reach normal Linux initialization. The
first important line in the log was:

```text
[0.000000] Linux version 6.18.71v8-sh+
(shourya@shourya-ThinkPad-X270-W10DG)
(aarch64-linux-gnu-gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0,
GNU ld (GNU Binutils for Ubuntu) 2.46)
#1 SMP PREEMPT Thu Dec 31 18:54:41 IST 2026
```

The full kernel banner confirms that this is a custom Raspberry Pi ARM64
kernel named `6.18.71v8-sh+`, built with the `aarch64-linux-gnu-gcc`
cross-compiler. It also confirms that Linux identifies the board correctly:

```text
Machine model: Raspberry Pi 4 Model B Rev 1.4
```

The booted command line was:

```text
console=ttyAMA0,115200 console=tty1 rootwait rw
```

This proves both the UART and HDMI console settings were passed to the kernel:

- `ttyAMA0,115200` is the serial console.
- `tty1` is the HDMI/framebuffer console.

The log also showed that the SD card is found and initialized:

```text
mmc0: SDHCI controller on fe340000.mmc [fe340000.mmc] using ADMA
```

At this point, the boot stopped with a root-filesystem error:

```text
VFS: Cannot open root device "" or unknown-block(0,0): error -19
Kernel panic - not syncing:
VFS: Unable to mount root fs on unknown-block(0,0)
```

The boot was not a kernel failure. U-Boot loaded Linux successfully, Linux
started, and the Raspberry Pi 4 hardware was detected. The missing piece was
the root filesystem because this boot used only `rootwait rw` and did not
provide a root partition such as `/dev/mmcblk0p2`.

Once a real root filesystem is prepared and mounted on partition 2, the
`bootargs` should include:

```text
setenv bootargs "console=ttyAMA0,115200 console=tty1 root=/dev/mmcblk0p2 rootfstype=ext4 rootwait rw"
```


## Serial setup

The serial converter was configured with:

- 115200 baud
- 8 data bits
- No parity
- 1 stop bit
- No flow control

```bash
sudo tio -b 115200 -d 8 -f none /dev/ttyUSB0
```

The Raspberry Pi UART also needs 3.3 V logic wiring:

- GPIO 14 -> USB UART RX
- GPIO 15 -> USB UART TX
- Ground -> Ground


## SD-card controller mapping

The MMC number was not assumed. We first ran:

```text
mmc list
```

The result was:

```text
mmcnr@7e300000: 1
mmc@7e340000: 0 (SD)
```

So in this boot session:

- MMC 0 is the SD card.
- MMC 1 is the `mmcnr@7e300000` controller.

The SD card was therefore accessed with:

```text
mmc dev 0
mmc info
fatls mmc 0:1
```

In U-Boot, `mmc 0:1` means partition 1 on MMC device 0.

MMC 1 failed for the SD-card operations and produced:

```text
Card did not respond to voltage select! : -110
Bad device specification mmc 1
```

The MMC number can change during probing or after a card reseat. The output of
`mmc list` should always be the final authority.


## Kernel and device tree

The valid ARM64 kernel was loaded from the FAT partition:

```text
fatload mmc 0:1 ${kernel_addr_r} Image
```

The Raspberry Pi 4 device tree was loaded with:

```text
fatload mmc 0:1 ${fdt_addr_r} bcm2711-rpi-4-b.dtb
```

The Linux kernel DTB is located here:

```text
arch/arm64/boot/dts/broadcom/bcm2711-rpi-4-b.dtb
```


## Linux boot commands

For a kernel-only boot test:

```text
setenv bootargs "console=ttyAMA0,115200 console=tty1 rootwait rw"
booti ${kernel_addr_r} - ${fdt_addr_r}
```

If partition 2 contains the Linux root filesystem:

```text
setenv bootargs "console=ttyAMA0,115200 console=tty1 root=/dev/mmcblk0p2 rootfstype=ext4 rootwait rw"
booti ${kernel_addr_r} - ${fdt_addr_r}
```

Reaching:

```text
Starting kernel ...
```

means U-Boot handed control to Linux successfully. It does not prove that Linux
found a valid root filesystem or initialized the serial console.


We also confirmed that when the kernel is booted manually from U-Boot
**without the `disable-bt` overlay and without manual overlay commands**, HDMI
can still display the Linux kernel logs on the monitor. This happens because
the Raspberry Pi firmware initializes the display first and Linux is also
booted with `console=tty1`, which sends console output to the framebuffer.

The serial and HDMI consoles are separate. The absence of UART output does not
mean the kernel failed: the kernel can continue on HDMI while UART output is
controlled by the UART/overlay configuration.


## `disable-bt` overlay

The overlay can be enabled in the Raspberry Pi firmware configuration:

```ini
enable_uart=1
dtoverlay=disable-bt
```

It can also be loaded manually by U-Boot:

```text
fdt addr ${fdt_addr_r}
fdt resize 8192
fatload mmc 0:1 0x06000000 overlays/disable-bt.dtbo
fdt apply 0x06000000
```

The manual overlay must not return an error. Earlier testing returned:

```text
failed on fdt_overlay_apply(): FDT_ERR_NOTFOUND
```

This meant the loaded base DTB did not contain a target required by that
overlay. The kernel may still boot without it, although Bluetooth may continue
to own UART 0 and serial console behavior may differ.


### Manual FDT commands in context

```text
fatload mmc 0:1 ${fdt_addr_r} bcm2711-rpi-4-b.dtb
fdt addr ${fdt_addr_r}
fdt resize 8192
fatload mmc 0:1 0x06000000 overlays/disable-bt.dtbo
fdt apply 0x06000000
```

These commands modify the live device tree before Linux starts:

- `fatload ... bcm2711-rpi-4-b.dtb` loads the base Raspberry Pi 4 DTB into RAM.
- `fdt addr ${fdt_addr_r}` tells U-Boot which DTB is the working tree.
- `fdt resize 8192` creates additional space for overlay properties and nodes.
- `fatload ... disable-bt.dtbo` loads the overlay into a separate RAM address.
- `fdt apply 0x06000000` applies the overlay to the working DTB.

The overlay is a set of changes, not a complete device tree. It must be applied
to a compatible base DTB. `FDT_ERR_NOTFOUND` means the overlay's target could
not be found in the loaded base DTB.

When the FDT/overlay commands are skipped, Linux can still be handed to the
kernel and boot normally. The Raspberry Pi firmware has already initialized
the HDMI display, and `console=tty1` sends kernel logs to that framebuffer.
In the test, HDMI from the Raspberry Pi showed the Linux kernel logs even
though the `disable-bt` overlay and the manual `fdt apply` commands were not
used.

The FDT commands mainly change the device-tree behavior before boot; they do
not decide whether the kernel can start. HDMI and UART are separate consoles,
so a successful HDMI console does not require serial console output to work.

After a successful `fdt apply`, use the already loaded `${fdt_addr_r}` as the
third argument to `booti`:

```text
booti ${kernel_addr_r} - ${fdt_addr_r}
```


## Complete current boot sequence

```text
mmc list
mmc dev 0
mmc info
fatls mmc 0:1
fatload mmc 0:1 ${kernel_addr_r} Image
fatload mmc 0:1 ${fdt_addr_r} bcm2711-rpi-4-b.dtb
setenv bootargs "console=ttyAMA0,115200 console=tty1 rootwait rw"
booti ${kernel_addr_r} - ${fdt_addr_r}
```

For an explicit overlay test, add these commands after loading the DTB and
before `booti`:

```text
fdt addr ${fdt_addr_r}
fdt resize 8192
fatload mmc 0:1 0x06000000 overlays/disable-bt.dtbo
fdt apply 0x06000000
```
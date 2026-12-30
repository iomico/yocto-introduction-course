# 💻 Homework — Rpi: U-Boot Build from Source

**Goal:** build U-Boot from upstream source for your Raspberry Pi, prepare the
remaining boot binaries, flash a bootable SD card, and confirm U-Boot starts on
the board over the serial console.

This assignment is deliberately **not** a copy-paste script. Each task tells you
*what* to achieve and *where to look*; you work out the exact commands. When
you're stuck or want to check your work, the verified commands are in the
[Answer Key](#-answer-key) at the end — try to reach them yourself first.


## Learning objectives

By the end you should be able to:

- Clone and build U-Boot from upstream source with a cross-compiler.
- Read a board's U-Boot documentation to find its architecture and `defconfig`.
- Identify which boot artifacts come from U-Boot and which come from the
  Raspberry Pi firmware, and why both are needed.
- Partition, format, and flash a bootable SD card by hand.
- Bring up U-Boot on real hardware over a serial console.

**Target hardware:** Raspberry Pi 4 (adapt for your model where noted).

## Before you start

- A Raspberry Pi 4, an SD card and a 3.3 V USB-to-serial adapter. No board? See
  [the QEMU route](#no-raspberry-pi-4-on-hand).
- The cross-compiler. The course image has it, with the prefix `aarch64-linux-gnu-`: see
  [`system-setup.md`](../system-setup.md). The Bootlin toolchain from the lecture works too, its prefix is
  `aarch64-linux-`.
- **Using the course image?** Build in the container. The SD card and the serial console belong to your laptop: do
  those steps in a normal terminal, not in the container. `~/work` is the same folder on both sides.
- Two more packages for U-Boot itself, `uuid-dev` and `libgnutls28-dev`. The course image has them. Without them
  the build stops with `uuid/uuid.h` or `gnutls/gnutls.h`: `No such file or directory`.


## 🛠️ Part 1 — Build the Binaries

Upstream U-Boot lives at <https://git.u-boot-project.org/u-boot/u-boot>. We clone its GitHub mirror,
<https://github.com/u-boot/u-boot.git>.

**Task 1.1 — Clone the source.**
Clone the repo. You have a choice to make: the full history, or just enough to
build one version.
- *Question:* what is the trade-off between a full clone and a shallow,
  single-branch clone? When would each matter?
- *Hint:* look at `--depth` and `--branch`. Build a known release, not random `master`.
  We use **`v2026.10`**.

**Task 1.2 — Identify your board.**
Read `doc/board/broadcom/raspberrypi.rst` in the source tree.
- Write down your board's **architecture** (32-bit vs 64-bit).
- Write down the **`defconfig` name** for your model.

**Task 1.3 — Install the toolchain.**
Read `doc/build/gcc.rst` and follow the instructions for *your* Linux
distribution and the cross-compiler for *your* architecture. In the course image both are
already there.
- *Decision:* a 32-bit Rpi needs the ARM32 cross toolchain; a 64-bit Rpi needs
  the ARM64 one. Which does your board need (from Task 1.2)?

**Task 1.4 — Configure the build.**
Apply the `defconfig` you found. Build into a separate `build/` output dir so the
source tree stays clean.
- *Hint:* U-Boot's build uses `make O=<dir> <defconfig>`.

**Task 1.5 — Point the build at your cross-compiler.**
Before building, tell the build system which toolchain and architecture to use.
- *Hint:* two environment variables — one names the toolchain prefix, one names
  the architecture.

**Task 1.6 — Build, then collect the output.**
Build the binaries into the same `build/` dir, then copy the U-Boot binary into a **separate working
folder** (you'll need it when flashing).

The build also produces device tree blobs (`.dtb`). Find the one for your board, but don't put it
on the card: you'll take that file from the Raspberry Pi firmware (Task 2.2).
- *Question:* the DTB filename encodes your model. For Rpi 4 it's
  `bcm2711-rpi-4-b.dtb`. What is the pattern, and what would the file be called
  for a Raspberry Pi 2 Model B?


## 💾 Part 2 — Prepare Binaries and Flash the SD Card

To make the SD card bootable, some required files live **outside** U-Boot — they
come from the Raspberry Pi firmware. Understanding *why* is part of the exercise.

**Task 2.1 — Fetch the firmware blobs.**
Clone the Raspberry Pi firmware repo
(<https://github.com/raspberrypi/firmware.git>) — a shallow single-branch clone
is enough (about 400 MB).

**Task 2.2 — Copy the right blobs.**
Into the same folder as your U-Boot binaries, copy the firmware files your model
needs. Figure out which ones apply to *your* board:
- the GPU bootloader stage (`bootcode.bin`) — needed by some models but not all;
- the GPU firmware and its fixup file (the `start*.elf` / `fixup*.dat` pair);
- the device tree blob for your board. Use this one, not the one from the U-Boot build: the
  `disable-bt` overlay only fits this one, and with it U-Boot calls the SD card `mmc 0`. With the
  other one the card is `mmc 1`, and `saveenv` fails;
- the `disable-bt` overlay — you'll need it later so U-Boot and the kernel share
  one UART console.
- *Question:* which of these does the Rpi 4 need, and which does it skip? Why is
  the `start*.elf` filename different across models?

**Task 2.3 — Write a minimal `config.txt`.**
The Raspberry Pi firmware reads `config.txt` first and it's what tells the board
to load U-Boot as the "kernel". Create one in the same folder that:
- enables the UART;
- loads `u-boot.bin` as the kernel;
- selects 64-bit mode (for a 64-bit board);
- applies the `disable-bt` overlay.
- *Gotcha:* 32-bit is the default — on an ARM32 board you must **remove** the
  64-bit flag.

**Task 2.4 — Find and format the SD card.**
Plug in the SD card and identify its device node (`/dev/sdX`) — get this wrong
and you can wipe the wrong disk, so verify it.
- *Hint:* `sudo dmesg` shows the most recent `/dev/sdX` activity.
Then give it an MS-DOS label with a single FAT32 partition and format it. Make
sure it isn't mounted first.

**Task 2.5 — Copy the boot files and flash.**
Mount the FAT32 partition and copy everything from your working folder: the GPU
firmware, the DTB, `u-boot.bin`, `config.txt`, and the overlay (into an
`overlays/` subdir). `sync` and unmount cleanly.

**Task 2.6 — Boot the board.**
Insert the SD card into the Rpi, connect the serial converter, and power on.
Capture the serial output. Success looks roughly like the log in the Answer Key —
you should land at a `U-Boot>` prompt.


## What to hand in

Put your files in `02-uboot/` on your fork and tag the commit `hw02-uboot`.

| # | Deliverable | Why we ask |
|---|---|---|
| 1 | Your **serial log** as text, from power-on to the `U-Boot>` prompt | This is the evidence that it boots |
| 2 | A short **`notes.md`**: the commands you used, your answers to the questions above, what broke and how you fixed it | The most interesting part to us |
| 3 | *Optional:* your `u-boot.bin` and `config.txt` | Lets us look at your build |


## No Raspberry Pi 4 on hand?

QEMU has a Raspberry Pi 4 machine, `raspi4b`, and your U-Boot runs on it up to the prompt. Do Part 1 as
written. For Part 2, make the SD card as a **file** and attach it to QEMU.
- *Hint:* `truncate`, `parted`, `mkfs.vfat --offset` and `mcopy` build a card image without a card and
  without `sudo`.
- *Hint:* QEMU doesn't run the Raspberry Pi firmware. You pass it U-Boot and a `.dtb` yourself, and here it
  is the `.dtb` from the U-Boot build that fits.
- *Question:* which of the files on your card are never used this way, and so stay untested?

You need QEMU 9.0 or newer; the course image has it. Say in your `notes.md` that you used QEMU, you are not
penalised for it.


## Important notes

1. Keep all the outputs you used on this stage, we will need them later on
2. Do not just repeat instructions, try to understand the what's and why's of what you are doing
3. Gather all doubts throughout your research, we will face them synchronously. This is the highest value of the course 


## ✅ Answer Key

> These are the verified commands for a **Raspberry Pi 4**. Adapt paths and
> filenames for other models. Try the tasks first — check here after.

<details>
<summary><strong>Part 1 — Build the Binaries</strong></summary>

Clone (full history):

```bash
git clone https://github.com/u-boot/u-boot.git
```

Clone (shallow, one version — much faster):

```bash
git clone --depth=1 --branch v2026.10 https://github.com/u-boot/u-boot.git
cd u-boot
```

Configure (Rpi 4 `defconfig`, out-of-tree build):

```bash
make O=build rpi_arm64_defconfig
```

Export the cross-compiler environment:

```bash
export CROSS_COMPILE=aarch64-linux-gnu-
export ARCH=arm64
```

Build, with the same `O=build` as before:

```bash
make O=build -j$(nproc)
```

Collect the output (into a separate working folder):

```bash
mkdir -p ~/work/boot
cp build/u-boot.bin ~/work/boot/
```

The `.dtb` files are in `build/arch/arm/dts/`.

> DTB naming pattern: `*-rpi-<NUM>-<LETTER>.dtb`.
> Example: Rpi 2B → `*-2-b.dtb` → `bcm2836-rpi-2-b.dtb`.

</details>

<details>
<summary><strong>Part 2 — Prepare Binaries and Flash the SD Card</strong></summary>

Fetch the firmware blobs:

```bash
cd ~/work
git clone --depth=1 --single-branch --branch master https://github.com/raspberrypi/firmware.git
```

You need these in the same dir as the U-Boot binary:

- `boot/bootcode.bin` — only Rpi 1/2/3, **not** Rpi 4
- `boot/start4.elf` — Rpi 4 (`start.elf` for Rpi 1/2/3)
- `boot/fixup4.dat` — Rpi 4 (`fixup.dat` for Rpi 1/2/3)
- `boot/bcm2711-rpi-4-b.dtb` — Rpi 4
- `boot/overlays/disable-bt.dtbo`

For the Rpi 4:

```bash
cd ~/work/firmware/boot
cp start4.elf fixup4.dat bcm2711-rpi-4-b.dtb overlays/disable-bt.dtbo ~/work/boot/
```

`config.txt` (Rpi 4):

```ini
enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt
```

> Remove `arm_64bit=1` on ARM32 boards.

Find the SD card device:

```bash
sudo dmesg   # look for the last /dev/sdX activity
```

Format (make sure it isn't mounted):

```bash
sudo umount /dev/sdX1                # if mounted
sudo parted /dev/sdX --script mklabel msdos mkpart primary fat32 1MiB 100%
sudo mkfs.vfat -F 32 /dev/sdX1
```

Mount and copy the boot files:

```bash
cd ~/work/boot
sudo mkdir -p /mnt/boot
sudo mount /dev/sdX1 /mnt/boot
sudo cp start4.elf fixup4.dat bcm2711-rpi-4-b.dtb u-boot.bin config.txt /mnt/boot/
sudo mkdir -p /mnt/boot/overlays
sudo cp disable-bt.dtbo /mnt/boot/overlays
sync
sudo umount /mnt/boot
```

</details>

<details>
<summary><strong>Expected serial output</strong></summary>

```text
U-Boot 2026.10 (Dec 23 2026 - 22:28:00 +0000)

DRAM:  3.9 GiB
RPI 4 Model B (0xc03115)
Core:  215 devices, 17 uclasses, devicetree: board
MMC:   mmcnr@7e300000: 1, mmc@7e340000: 0
Loading Environment from FAT... Unable to read "uboot.env" from mmc0:1...
In:    serial,usbkbd
Out:   serial,vidconsole
Err:   serial,vidconsole
Net:   eth0: ethernet@7d580000

PCIe BRCM: link up, 5.0 Gbps x1 (SSC)
starting USB...
USB XHCI 1.00
Bus xhci_pci: 2 USB Device(s) found
       scanning usb for storage devices... 0 Storage Device(s) found
Hit any key to stop autoboot: 0
U-Boot>
```

- `Unable to read "uboot.env"` is normal: nobody has saved an environment on this card yet.
- If you don't press a key, U-Boot looks for something to boot on the card, on USB and on the network. It
  prints a page of errors (`Card did not respond to voltage select!`, `PHY startup failed`), finds nothing
  and gives you the same prompt.
- `MMC: mmc@7e300000: 0, mmc@7e340000: 1` means that the `.dtb` from the U-Boot build is on your card. Replace
  it with the one from the firmware repo (Task 2.2).

</details>

<details>
<summary><strong>QEMU route</strong></summary>

Make the card image, with the same files as on a real card:

```bash
cd ~/work
truncate -s 256M card.img
parted -s card.img mklabel msdos mkpart primary fat32 1MiB 100%
mkfs.vfat -F 32 --offset 2048 card.img 261120
mmd -i card.img@@1M ::/overlays
mcopy -i card.img@@1M boot/start4.elf boot/fixup4.dat boot/bcm2711-rpi-4-b.dtb boot/u-boot.bin boot/config.txt ::/
mcopy -i card.img@@1M boot/disable-bt.dtbo ::/overlays/
```

`1MiB` is sector 2048, and 261120 is the size of the partition in KiB (255 MiB). In the course image `parted`
prints `udevadm: not found`, which is harmless.

Boot it:

```bash
qemu-system-aarch64 -M raspi4b -kernel u-boot/build/u-boot.bin \
  -dtb u-boot/build/arch/arm/dts/bcm2711-rpi-4-b.dtb \
  -drive if=sd,file=card.img,format=raw \
  -display none -serial null -serial mon:stdio
```

You land at the same `U-Boot>` prompt, and `fatls mmc 0:1` lists your files. Quit with **Ctrl-A, then X**. The
firmware files, `config.txt`, the `.dtb` and the overlay on the card stay untested: only the real board
reads them.

</details>

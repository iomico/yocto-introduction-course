# Raspberry Pi 3 Model B — U-Boot Build and Hardware Bring-up

This document covers the cross-compilation of upstream U-Boot (`v2026.07`) for the Raspberry Pi 3 Model B (64-bit) and its verification on physical hardware over UART.

## Hardware
* **Board:** Raspberry Pi 3 Model B
* **SoC:** Broadcom BCM2837
* **ARCH:** `arm64` (`arm` family)
* **Build architecture:** ARM 64-bit
* **Serial interface:** 3.3 V USB-to-TTL UART
* **Console:** 115200 baud, 8N1

## U-Boot Build Specifications
* **Upstream repository:** `https://source.denx.de/u-boot/u-boot.git` 
* **Version:** `v2026.07`
* **Defconfig:** `rpi_3_defconfig`
* **Architecture:** `arm64`
* **Cross compiler:** `aarch64-linux-gcc`
* **Device tree:** `bcm2837-rpi-3-b.dtb`

## Boot Files
* `u-boot.bin`: Built from U-Boot source.
* `bcm2837-rpi-3-b.dtb`: Board device tree binary.
* `bootcode.bin`: First-stage GPU firmware bootloader.
* `start.elf`: GPU firmware.
* `fixup.dat`: GPU memory split fixup file.
* `disable-bt.dtbo`: Device tree overlay used to disable Bluetooth UART usage and route the primary UART (PL011) to GPIO pins 14/15.
* `config.txt`: Bootloader configuration file that enables UART, switches to 64-bit mode, loads the overlay, and boots `u-boot.bin`.

---

## 1. Prepare Course Git Branch

```bash
cd ~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course

git status
git switch l2-homework
git pull origin l2-homework

git switch -c hw02-uboot
git branch
```

---

## 2. Clone Upstream U-Boot Source

**Comparison of clone approaches:**
* **Full clone:** Includes the complete Git history; useful for investigating historical changes and performing development across revisions.
* **Shallow clone (`--depth=1`):** Downloads limited history for the selected revision; faster and smaller, suitable for building a known release tag.

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git clone --depth=1 --branch v2026.07 https://u-boot-project.org
Cloning into 'u-boot'...
remote: Enumerating objects: 40223, done.
remote: Counting objects: 100% (40223/40223), done.
remote: Compressing objects: 100% (35384/35384), done.
remote: Total 40223 (delta 7082), reused 21613 (delta 4271), pack-reused 0 (from 0)
Receiving objects: 100% (40223/40223), 53.65 MiB | 385.00 KiB/s, done.
Resolving deltas: 100% (7082/7082), done.
Note: switching to 'ece349ade2973e220f524ce59e59711cc919263f'.
You are in 'detached HEAD' state. You can look around, make experimental
changes and commit them, and you can discard any commits you make in this
state without impacting any branches by switching back to a branch.
If you want to create a new branch to retain commits you create, you may
do so (now or later) by using -c with the switch command. Example:
  git switch -c <new-branch-name>
Or undo this operation with:
  git switch -
Turn off this advice by setting config variable advice.detachedHead to false
Updating files: 100% (38022/38022), done.

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ ls
toolchain  u-boot  yocto-introduction-course

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ ls
api   board  cmd     config.mk  COPYING  doc      dts  examples  include  Kconfig  Licenses     Makefile  post    scripts  tools
arch  boot   common  configs    disk     drivers  env  fs        Kbuild   lib      MAINTAINERS  net       README  test

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ git branch
* (no branch)

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ git status
Not currently on any branch.
nothing to commit, working tree clean
```

---

## 3. Inspect Board Documentation and Configuration

Reference documentation: `doc/board/broadcom/raspberrypi.rst`

```text
Raspberry Pi
About this
This document describes the information about Raspberry Pi boards
and it's usage steps.
Raspberry Pi boards
List of the supported Rasbperry Pi boards and the corresponding defconfig files:
32 bit
rpi_defconfig
- Raspberry Pi
rpi_0_w_defconfig
- Raspberry Pi 1
- Raspberry Pi zero
rpi_2_defconfig
- Raspberry Pi 2
rpi_3_32b_defconfig
- Raspberry Pi 3b
rpi_4_32b_defconfig
- Raspberry Pi 4b
64 bit
rpi_3_defconfig
- Raspberry Pi 3b
rpi_3_b_plus_defconfig
- Raspberry Pi 3b+
rpi_4_defconfig
- Raspberry Pi 4b
rpi_arm64_defconfig
- Raspberry Pi 3b
- Raspberry Pi 3b+
- Raspberry Pi 4b
- Raspberry Pi 400
- Raspberry Pi CM 3
- Raspberry Pi CM 3+
- Raspberry Pi CM 4
- Raspberry Pi zero 2 w
rpi_arm64_defconfig uses the device-tree provided by the firmware instead of
the embedded one. It allows to use the same U-Boot binary to boot different
boards.
```

### Verify Defconfig and Device Tree Source

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ ls configs/rpi_3_*
configs/rpi_3_32b_defconfig  configs/rpi_3_b_plus_defconfig  configs/rpi_3_defconfig

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ find arch/arm/dts -name '*rpi-3-b*.dts' -o -name '*rpi-3-b*.dtb'
arch/arm/dts/bcm2837-rpi-3-b.dts
arch/arm/dts/bcm2837-rpi-3-b-plus.dts
```

Confirmed configuration for Raspberry Pi 3 Model B (64-bit):
* **Defconfig:** `rpi_3_defconfig`
* **Expected DTB:** `bcm2837-rpi-3-b.dtb`

---

## 4. Configure Cross-Compiler Toolchain

Export the AArch64 toolchain path and verify the compiler and linker versions:

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ export PATH=/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/toolchain/aarch64--glibc--stable-2024.05-1/bin:$PATH

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ echo $PATH
/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/toolchain/aarch64--glibc--stable-2024.05-1/bin:/home/sandeep/.local/bin:/home/sandeep/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin:/snap/bin

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ aarch64-linux-gcc --version
aarch64-linux-gcc.br_real (Buildroot 2021.11-12449-g1bef613319) 13.3.0
Copyright (C) 2023 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ aarch64-linux-ld --version
GNU ld (GNU Binutils) 2.41
Copyright (C) 2023 Free Software Foundation, Inc.
This program is free software; you may redistribute it under the terms of
the GNU General Public License version 3 or (at your option) a later version.
This program has absolutely no warranty.
```

---

## 5. Configure and Build U-Boot

### Generate `.config`

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ cd u-boot/
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ make O=build rpi_3_defconfig
make[1]: Entering directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'
  HOSTCC  scripts/basic/fixdep
  GEN     Makefile
  HOSTCC  scripts/kconfig/conf.o
  YACC    scripts/kconfig/zconf.tab.[ch]
  LEX     scripts/kconfig/zconf.lex.c
  HOSTCC  scripts/kconfig/zconf.tab.o
  HOSTLD  scripts/kconfig/conf
#
# configuration written to .config
#
make[1]: Leaving directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'
```

### Set Environment Variables and Compile

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ export CROSS_COMPILE=aarch64-linux-
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ export ARCH=arm64

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build$ make -j$(nproc)
  GEN     Makefile
scripts/kconfig/conf  --syncconfig Kconfig
  UPD     include/config.h
  CFG     u-boot.cfg
  GEN     include/autoconf.mk.dep
  GEN     include/autoconf.mk
  GEN     Makefile
  UPD     include/generated/timestamp_autogenerated.h
  UPD     include/generated/dt.h
  ENVC    include/generated/env.txt
  UPD     include/config/uboot.release
  Using .. as source for U-Boot
  ENVP    include/generated/env.in
  UPD     include/generated/version_autogenerated.h
  HOSTCC  scripts/dtc/dtc.o
  ENVT    include/generated/environment.h
  HOSTCC  scripts/dtc/flattree.o
  HOSTCC  scripts/dtc/fstree.o
  HOSTCC  scripts/dtc/data.o
  HOSTCC  scripts/dtc/livetree.o
  HOSTCC  scripts/dtc/treesource.o
  HOSTCC  scripts/dtc/srcpos.o
  HOSTCC  scripts/dtc/checks.o
  HOSTCC  scripts/dtc/util.o
  LEX     scripts/dtc/dtc-lexer.lex.c
  YACC    scripts/dtc/dtc-parser.tab.[ch]
  HOSTCC  scripts/dtc/libfdt/fdt.o
  HOSTCC  scripts/dtc/libfdt/fdt_ro.o
  HOSTCC  scripts/dtc/libfdt/fdt_wip.o
  HOSTCC  scripts/dtc/libfdt/fdt_sw.o
  HOSTCC  scripts/dtc/libfdt/fdt_rw.o
  HOSTCC  scripts/dtc/libfdt/fdt_strerror.o
  HOSTCC  scripts/dtc/libfdt/fdt_empty_tree.o
  HOSTCC  scripts/dtc/libfdt/fdt_addresses.o
  HOSTCC  scripts/dtc/libfdt/fdt_overlay.o
  HOSTCC  scripts/dtc/fdtoverlay.o
  HOSTCC  scripts/dtc/dtc-lexer.lex.o
Use code with caution.
HOSTCC  scripts/dtc/dtc-parser.tab.o
HOSTLD  scripts/dtc/fdtoverlay
HOSTLD  scripts/dtc/dtc
CC      lib/asm-offsets.s
CC      arch/arm/lib/asm-offsets.s
UPD     include/generated/asm-offsets.h
UPD     include/generated/generic-asm-offsets.h
LDS     u-boot.lds
AR      tools/built-in.a
HOSTCC  tools/bmp_logo
HOSTCC  tools/gen_eth_addr
HOSTCC  tools/gen_ethaddr_crc.o
WRAP    tools/generated/lib/crc8.c
HOSTCC  tools/img2srec
HOSTCC  tools/mkenvimage.o
HOSTCC  tools/os_support.o
WRAP    tools/generated/lib/crc32.c
HOSTCC  tools/amlimage.o
HOSTCC  tools/aisimage.o
HOSTCC  tools/atmelimage.o
HOSTCC  tools/fit_common.o
HOSTCC  tools/fit_image.o
HOSTCC  tools/image-host.o
WRAP    tools/generated/boot/image-fit.c
HOSTCC  tools/image-sig-host.o
WRAP    tools/generated/boot/image-fit-sig.c
WRAP    tools/generated/boot/image-cipher.c
WRAP    tools/generated/boot/fdt_region.c
WRAP    tools/generated/boot/bootm.c
HOSTCC  tools/generated/lib/crc32.o
HOSTCC  tools/default_image.o
WRAP    tools/generated/lib/fdtdec_common.c
WRAP    tools/generated/lib/fdtdec.c
WRAP    tools/generated/boot/image.c
WRAP    tools/generated/boot/image-host.c
HOSTCC  tools/imagetool.o
HOSTCC  tools/imximage.o
HOSTCC  tools/imx8image.o
HOSTCC  tools/imx8mimage.o
HOSTCC  tools/kwbimage.o
WRAP    tools/generated/lib/md5.c
HOSTCC  tools/lpc32xximage.o
HOSTCC  tools/mxsimage.o
HOSTCC  tools/omapimage.o
HOSTCC  tools/pblimage.o
HOSTCC  tools/pbl_crc32.o
HOSTCC  tools/renesas_spkgimage.o
HOSTCC  tools/sfspl.o
HOSTCC  tools/vybridimage.o
HOSTCC  tools/stm32image.o
WRAP    tools/generated/lib/rc4.c
HOSTCC  tools/rkcommon.o
HOSTCC  tools/rkimage.o
HOSTCC  tools/rksd.o
HOSTCC  tools/rkspi.o
HOSTCC  tools/socfpgaimage.o
HOSTCC  tools/sunxi_egon.o
WRAP    tools/generated/lib/crc16-ccitt.c
WRAP    tools/generated/lib/hash-checksum.c
WRAP    tools/generated/lib/sha1.c
WRAP    tools/generated/lib/sha256.c
WRAP    tools/generated/lib/sha256_common.c
WRAP    tools/generated/lib/sha512.c
WRAP    tools/generated/common/hash.c
HOSTCC  tools/ublimage.o
HOSTCC  tools/zynqimage.o
HOSTCC  tools/zynqmpimage.o
HOSTCC  tools/zynqmpbif.o
WRAP    tools/generated/lib/fdt-libcrypto.c
HOSTCC  tools/sunxi_toc0.o
HOSTCC  tools/libfdt/fdt.o
HOSTCC  tools/libfdt/fdt_ro.o
HOSTCC  tools/libfdt/fdt_wip.o
HOSTCC  tools/libfdt/fdt_sw.o
HOSTCC  tools/libfdt/fdt_rw.o
HOSTCC  tools/libfdt/fdt_strerror.o
HOSTCC  tools/libfdt/fdt_empty_tree.o
HOSTCC  tools/libfdt/fdt_addresses.o
HOSTCC  tools/libfdt/fdt_overlay.o
HOSTCC  tools/gpimage.o
HOSTCC  tools/gpimage-common.o
HOSTCC  tools/mtk_image.o
HOSTCC  tools/mtk_nand_headers.o
WRAP    tools/generated/lib/ecdsa/ecdsa-libcrypto.c
WRAP    tools/generated/lib/rsa/rsa-sign.c
WRAP    tools/generated/lib/rsa/rsa-verify.c
WRAP    tools/generated/lib/rsa/rsa-mod-exp.c
WRAP    tools/generated/lib/aes/aes-encrypt.c
HOSTCC  tools/dumpimage.o
WRAP    tools/generated/lib/aes/aes-decrypt.c
HOSTCC  tools/generated/boot/image-fit.o
HOSTCC  tools/generated/boot/image-fit-sig.o
HOSTCC  tools/generated/boot/image-cipher.o
HOSTCC  tools/generated/boot/fdt_region.o
HOSTCC  tools/generated/boot/bootm.o
HOSTCC  tools/generated/lib/fdtdec_common.o
HOSTCC  tools/generated/lib/fdtdec.o
HOSTCC  tools/generated/boot/image.o
HOSTCC  tools/generated/boot/image-host.o
HOSTCC  tools/generated/lib/md5.o
HOSTCC  tools/generated/lib/rc4.o
HOSTCC  tools/generated/lib/crc16-ccitt.o
HOSTCC  tools/generated/lib/hash-checksum.o
HOSTCC  tools/generated/lib/sha1.o
HOSTCC  tools/generated/lib/sha256.o
HOSTCC  tools/generated/lib/sha256_common.o
HOSTCC  tools/generated/lib/sha512.o
HOSTCC  tools/generated/common/hash.o
HOSTCC  tools/generated/lib/fdt-libcrypto.o
HOSTCC  tools/generated/lib/ecdsa/ecdsa-libcrypto.o
HOSTCC  tools/generated/lib/rsa/rsa-sign.o
HOSTCC  tools/generated/lib/rsa/rsa-verify.o
HOSTCC  tools/generated/lib/rsa/rsa-mod-exp.o
HOSTCC  tools/generated/lib/aes/aes-encrypt.o
HOSTCC  tools/generated/lib/aes/aes-decrypt.o
HOSTCC  tools/mkimage.o
HOSTCC  tools/fit_info.o
HOSTCC  tools/fdt_add_pubkey.o
WRAP    tools/generated/boot/image-pre-load.c
HOSTCC  tools/preload_check_sign.o
HOSTCC  tools/proftool.o
WRAP    tools/generated/lib/abuf.c
HOSTCC  tools/relocate-rela
HOSTCC  tools/fdtgrep.o
HOSTCC  tools/spl_size_limit
WRAP    tools/generated/lib/uuid.c
HOSTCC  tools/mkeficapsule.o
tools/bmp_logo --gen-info ../tools/logos/denx.bmp > include/bmp_logo.h
tools/bmp_logo --gen-bmp ../tools/logos/denx.bmp > include/bmp_logo_data.h
HOSTCC  tools/generated/lib/crc8.o
HOSTLD  tools/mkenvimage
HOSTLD  tools/dumpimage
HOSTLD  tools/mkimage
HOSTLD  tools/fit_info
HOSTLD  tools/fdt_add_pubkey
HOSTCC  tools/generated/boot/image-pre-load.o
HOSTCC  tools/generated/lib/abuf.o
HOSTLD  tools/fdtgrep
HOSTCC  tools/generated/lib/uuid.o
HOSTLD  tools/gen_ethaddr_crc
HOSTLD  tools/preload_check_sign
HOSTLD  tools/proftool
HOSTLD  tools/mkeficapsule
AR      arch/arm/cpu/built-in.a
AS      arch/arm/cpu/armv8/start.o
CC      arch/arm/cpu/armv8/cpu.o
CC      arch/arm/cpu/armv8/generic_timer.o
AR      arch/arm/lib/lib.a
CC      arch/arm/lib/image.o
CC      arch/arm/cpu/armv8/cache_v8.o
AS      arch/arm/cpu/armv8/cache.o
AS      arch/arm/cpu/armv8/exceptions.o
CC      arch/arm/lib/bootm.o
CC      arch/arm/cpu/armv8/exception_level.o
AS      arch/arm/cpu/armv8/tlb.o
AS      arch/arm/lib/crt0_64.o
AS      arch/arm/lib/setjmp_aarch64.o
CC      arch/arm/mach-bcm283x/init.o
AS      arch/arm/lib/relocate_64.o
AS      arch/arm/cpu/armv8/transition.o
CC      arch/arm/mach-bcm283x/reset.o
CC      arch/arm/lib/bootm-fdt.o
CC      arch/arm/cpu/armv8/fwcall.o
CC      arch/arm/mach-bcm283x/mbox.o
CC      arch/arm/mach-bcm283x/msg.o
CC      arch/arm/lib/bdinfo.o
CC      arch/arm/cpu/armv8/cpu-dt.o
CC      arch/arm/lib/sections.o
CC      arch/arm/lib/stack.o
CC      arch/arm/cpu/armv8/sysinfo.o
CC      arch/arm/mach-bcm283x/phys2bus.o
CC      arch/arm/lib/gic-v2.o
AR      arch/arm/mach-bcm283x/built-in.a
CC      arch/arm/lib/interrupts_64.o
AR      arch/arm/cpu/armv8/built-in.a
CC      arch/arm/lib/reset.o
CC      board/raspberrypi/rpi/rpi.o
AS      board/raspberrypi/rpi/lowlevel_init.o
CC      arch/arm/lib/cache.o
CC      arch/arm/lib/psci-dt.o
CC      boot/bootm.o
AR      arch/arm/lib/built-in.a
CC      cmd/boot.o
AR      cmd/arm/built-in.a
CC      common/init/board_init.o
AR      board/raspberrypi/rpi/built-in.a
CC      disk/part.o
CC      cmd/bootm.o
CC      boot/bootm_os.o
AR      common/init/built-in.a
CC      common/main.o
CC      cmd/help.o
CC      boot/pxe_utils.o
CC      disk/disk-uclass.o
CC      common/memtop.o
CC      cmd/panic.o
CC      cmd/version.o
CC      disk/part_dos.o
CC      common/exports.o
CC      cmd/blk_common.o
CC      common/cli_getch.o
CC      cmd/bootflow.o
CC      disk/part_iso.o
CC      boot/image.o
CC      common/cli_simple.o
CC      disk/part_efi.o
CC      cmd/source.o
CC      common/cli_readline.o
CC      boot/image-board.o
CC      cmd/bdinfo.o
CC      common/cli_hush.o
CC      boot/bootdev-uclass.o
CC      cmd/blkcache.o
AR      disk/built-in.a
CC      drivers/block/blk-uclass.o
CC      cmd/bootefi.o
CC      boot/bootflow.o
CC      common/autoboot.o
CC      cmd/booti.o
CC      drivers/block/blkcache.o
CC      cmd/cls.o
CC      common/version.o
CC      cmd/console.o
CC      common/board_f.o
AR      drivers/block/built-in.a
CC      boot/bootmeth-uclass.o
CC      drivers/core/device.o
CC      cmd/dm.o
CC      cmd/cyclic.o
CC      common/board_r.o
CC      boot/bootstd-uclass.o
CC      cmd/echo.o
CC      common/miiphyutil.o
CC      drivers/core/fdtaddr.o
CC      cmd/efidebug.o
CC      boot/bootmeth_extlinux.o
CC      common/usb.o
CC      drivers/core/lists.o
CC      boot/bootmeth_pxe.o
CC      drivers/core/root.o
CC      cmd/efi_common.o
CC      boot/bootmeth_efi.o
CC      cmd/eficonfig.o
CC      drivers/core/uclass.o
CC      common/usb_hub.o
CC      boot/bootmeth_script.o
CC      boot/bootmeth_efi_mgr.o
CC      common/usb_storage.o
CC      drivers/core/util.o
CC      boot/fdt_support.o
CC      cmd/elf.o
CC      drivers/core/tag.o
CC      cmd/exit.o
CC      common/iomux.o
CC      drivers/core/devres.o
CC      cmd/ext4.o
CC      common/splash.o
CC      cmd/ext2.o
CC      drivers/core/device-remove.o
CC      cmd/fat.o
CC      common/menu.o
CC      boot/fdt_simplefb.o
CC      drivers/core/simple-bus.o
CC      cmd/fdt.o
CC      drivers/core/dump.o
CC      boot/image-fdt.o
CC      common/usb_kbd.o
AR      boot/built-in.a
CC      drivers/core/of_extra.o
CC      cmd/fs.o
CC      cmd/gpio.o
CC      common/console.o
CC      drivers/core/ofnode.o
CC      drivers/core/read_extra.o
CC      cmd/itest.o
CC      common/dlmalloc.o
CC      drivers/core/ofnode_graph.o
CC      cmd/load.o
CC      common/malloc_simple.o
CC      common/cyclic.o
CC      common/event.o
CC      cmd/mem.o
AR      drivers/core/built-in.a
CC      drivers/dfu/dfu.o
CC      drivers/gpio/gpio-uclass.o
CC      common/hash.o
CC      cmd/mii.o
CC      common/memsize.o
CC      drivers/dfu/dfu_mmc.o
CC      cmd/mdio.o
CC      common/stdio.o
CC      drivers/gpio/bcm2835_gpio.o
CC      cmd/sleep.o
CC      drivers/dfu/dfu_alt.o
CC      common/cli.o
AR      drivers/gpio/built-in.a
CC      cmd/mmc.o
CC      cmd/net.o
AR      drivers/dfu/built-in.a
AR      drivers/i2c/built-in.a
CC      drivers/input/key_matrix.o
CC      common/command.o
CC      cmd/net-common.o
CC      drivers/mmc/mmc.o
CC      drivers/input/input.o
CC      cmd/nvedit.o
CC      common/s_record.o
CC      drivers/input/keyboard-uclass.o
CC      common/xyzModem.o
CC      cmd/nvedit_efi.o
AR      drivers/input/built-in.a
AR      drivers/mtd/nand/built-in.a
AR      common/built-in.a
AR      drivers/mtd/onenand/built-in.a
CC      drivers/mmc/mmc-uclass.o
AR      drivers/usb/cdns3/built-in.a
AR      drivers/mtd/spi/built-in.a
AR      drivers/mtd/built-in.a
CC      cmd/part.o
CC      drivers/usb/common/common.o
AR      drivers/net/airoha/built-in.a
AR      drivers/net/mscc_eswitch/built-in.a
AR      drivers/net/phy/mediatek/built-in.a
AR      drivers/net/phy/airoha/built-in.a
CC      drivers/usb/common/dwc2_core.o
CC      drivers/net/phy/phy.o
CC      cmd/pinmux.o
CC      drivers/mmc/mmc_bootdev.o
AR      drivers/usb/common/built-in.a
AR      drivers/net/qe/built-in.a
CC      cmd/pxe.o
CC      drivers/mmc/mmc_write.o
AR      drivers/pinctrl/nxp/built-in.a
CC      drivers/pinctrl/broadcom/pinctrl-bcm283x.o
CC      cmd/setexpr.o
AR      drivers/net/phy/built-in.a
AR      drivers/net/ti/built-in.a
AR      drivers/net/built-in.a
CC      drivers/mmc/sdhci.o
AR      drivers/power/pmic/built-in.a
AR      drivers/power/regulator/built-in.a
AR      drivers/power/built-in.a
CC      drivers/serial/serial-uclass.o
CC      cmd/test.o
AR      drivers/pinctrl/broadcom/built-in.a
CC      drivers/pinctrl/pinctrl-uclass.o
CC      cmd/unlz4.o
AR      drivers/pinctrl/built-in.a
CC      drivers/serial/serial_pl01x.o
CC      drivers/mmc/bcm2835_sdhci.o
CC      cmd/unzip.o
AR      drivers/usb/dwc3/built-in.a
CC      drivers/mmc/bcm2835_sdhost.o
CC      cmd/lzmadec.o
CC      drivers/sysinfo/sysinfo-uclass.o
CC      drivers/serial/serial_bcm283x_mu.o
CC      cmd/usb.o
CC      drivers/serial/serial_bcm283x_pl011.o
CC      drivers/sysinfo/smbios.o
AR      drivers/mmc/built-in.a
AR      drivers/video/ti/built-in.a
AR      drivers/video/imx/built-in.a
AR      drivers/serial/built-in.a
AR      drivers/sysinfo/built-in.a
AR      drivers/video/bridge/built-in.a
AR      drivers/bus/built-in.a
AR      drivers/ata/built-in.a
AR      drivers/video/sunxi/built-in.a
AR      drivers/cache/built-in.a
CC      drivers/cpu/cpu-uclass.o
CC      cmd/disk.o
AR      drivers/video/tegra/built-in.a
AR      drivers/crypto/aes/built-in.a
CC      drivers/video/backlight-uclass.o
AR      drivers/crypto/rsa_mod_exp/built-in.a
CC      drivers/crypto/fsl/sec.o
CC      drivers/cpu/bcm283x_cpu.o
CC      drivers/video/console_normal.o
AR      drivers/crypto/fsl/built-in.a
CC      cmd/video.o
AR      drivers/crypto/hash/built-in.a
AR      drivers/crypto/aspeed/built-in.a
AR      drivers/crypto/nuvoton/built-in.a
CC      cmd/fs_uuid.o
AR      drivers/crypto/tegra/built-in.a
CC      drivers/video/console_core.o
AR      drivers/crypto/built-in.a
CC      drivers/misc/irq-uclass.o
CC      drivers/cpu/armv8_cpu.o
CC      cmd/ximg.o
CC      drivers/video/video-uclass.o
AR      drivers/cpu/built-in.a
AR      drivers/misc/built-in.a
AR      drivers/rtc/built-in.a
AR      drivers/usb/emul/built-in.a
AR      cmd/built-in.a
AR      drivers/sound/built-in.a
AR      drivers/scsi/built-in.a
CC      drivers/usb/eth/usb_ether.o
AR      drivers/spmi/built-in.a
AR      drivers/watchdog/built-in.a
AR      drivers/mailbox/built-in.a
AR      drivers/memory/built-in.a
CC      drivers/usb/host/usb-uclass.o
AR      drivers/mfd/built-in.a
CC      drivers/usb/eth/smsc95xx.o
AR      drivers/pwm/built-in.a
AR      drivers/usb/isp1760/built-in.a
CC      drivers/video/vidconsole-uclass.o
CC      drivers/usb/host/usb_bootdev.o
CC      drivers/usb/eth/lan7x.o
AR      drivers/reset/built-in.a
AR      drivers/iommu/built-in.a
CC      drivers/usb/host/dwc2.o
AR      drivers/smem/built-in.a
AR      drivers/thermal/built-in.a
AR      drivers/usb/mtu3/built-in.a
CC      drivers/video/video_bmp.o
AR      drivers/axi/built-in.a
CC      drivers/usb/eth/lan78xx.o
AR      drivers/usb/musb-new/built-in.a
CC      drivers/video/panel-uclass.o
AR      drivers/usb/phy/built-in.a
AR      drivers/ufs/built-in.a
AR      drivers/soc/built-in.a
AR      drivers/usb/eth/built-in.a
AR      drivers/usb/tcpm/built-in.a
AR      drivers/usb/host/built-in.a
CC      drivers/video/simple_panel.o
TTF     drivers/video/u_boot_logo.bmp.S
CC      drivers/video/bcm2835.o
AS      drivers/video/u_boot_logo.bmp.o
AR      drivers/usb/ulpi/built-in.a
CC      env/common.o
CC      fs/ext4/ext4fs.o
CC      lib/efi_driver/efi_uclass.o
AR      drivers/video/built-in.a
AR      drivers/built-in.a
CC      fs/ext4/ext4_common.o
CC      lib/efi_driver/efi_block_device.o
CC      env/env.o
CC      env/attr.o
CC      env/flags.o
CC      fs/fat/fat_write.o
CC      fs/ext4/dev.o
AR      lib/efi_driver/built-in.a
CC      lib/efi_loader/efi_bootmgr.o
AR      fs/ext4/built-in.a
CC      env/callback.o
CC      net/arp.o
CC      env/fat.o
CC      lib/efi_loader/efi_bootbin.o
CC      net/bootp.o
AR      env/built-in.a
CC      net/net.o
CC      lib/efi_loader/efi_boottime.o
CC      fs/fs.o
CC      net/ping.o
AR      fs/fat/built-in.a
CC      fs/fs_internal.o
CC      net/tftp.o
CC      lib/efi_loader/efi_helper.o
AR      fs/built-in.a
CC      lib/efi_loader/efi_capsule.o
CC      net/eth-uclass.o
CC      lib/efi_loader/efi_firmware.o
CC      lib/efi_loader/efi_console.o
CC      lib/efi_loader/efi_device_path.o
CC      net/eth_bootdev.o
CC      net/eth_common.o
CC      net/net-common.o
CC      lib/efi_loader/efi_device_path_to_text.o
CC      lib/efi_loader/efi_device_path_utilities.o
AR      net/built-in.a
CC      lib/efi_loader/efi_dt_fixup.o
CC      lib/efi_loader/efi_fdt.o
CC      lib/efi_loader/efi_file.o
CC      lib/efi_loader/efi_hii.o
CC      lib/lzma/LzmaDec.o
CC      lib/efi_loader/efi_hii_config.o
CC      lib/efi_loader/efi_image_loader.o
AR      lib/crypto/built-in.a
CC      lib/lzma/LzmaTools.o
CC      lib/zlib/zlib.o
CC      lib/efi_loader/efi_load_options.o
CC      lib/efi_loader/efi_memory.o
CC      lib/efi_loader/efi_root_node.o
AR      lib/lzma/built-in.a
CC      lib/libfdt/fdt.o
CC      lib/efi_loader/efi_runtime.o
CC      lib/libfdt/fdt_ro.o
CC      lib/libfdt/fdt_wip.o
AR      lib/zlib/built-in.a
CC      lib/charset.o
CC      lib/efi_loader/efi_setup.o
CC      lib/libfdt/fdt_strerror.o
CC      lib/libfdt/fdt_sw.o
CC      lib/efi_loader/efi_string.o
CC      lib/crc8.o
CC      lib/efi_loader/efi_unicode_collation.o
CC      lib/smbios.o
CC      lib/efi_loader/efi_var_common.o
CC      lib/libfdt/fdt_rw.o
CC      lib/efi_loader/efi_var_mem.o
CC      lib/efi_loader/efi_variable.o
CC      lib/efi_loader/efi_var_file.o
CC      lib/libfdt/fdt_empty_tree.o
CC      lib/efi_loader/efi_watchdog.o
CC      lib/efi_loader/efi_esrt.o
CC      lib/efi_loader/efi_gop.o
CC      lib/libfdt/fdt_addresses.o
CC      lib/efi_loader/efi_disk.o
CC      lib/ldiv.o
CC      lib/libfdt/fdt_overlay.o
CC      lib/net_utils.o
CC      lib/efi_loader/efi_net.o
CC      lib/efi_loader/efi_smbios.o
CC      lib/efi_loader/efi_load_initrd.o
AR      lib/libfdt/built-in.a
CC      lib/rc4.o
CC      lib/list_sort.o
CC      lib/efi_loader/efi_conformance.o
CC      lib/crc16.o
CC      lib/crc16-ccitt.o
CC      lib/hash-checksum.o
CC      lib/sha1.o
CC      lib/gunzip.o
CC      lib/efi_loader/efi_debug_support.o
CC      lib/lz4_wrapper.o
CC      lib/fdtdec_common.o
CC      lib/efi_loader/helloworld.o
CC      lib/fdtdec.o
AS      lib/efi_loader/efi_crt0.o
CC      lib/efi_loader/efi_reloc.o
CC      lib/efi_loader/efi_freestanding.o
CC      lib/qsort.o
CC      lib/efi_loader/smbiosdump.o
CC      lib/hashtable.o
CC      lib/errno.o
CC      lib/efi_loader/initrddump.o
CC      lib/display_options.o
CC      lib/efi_loader/dtbdump.o
CC      lib/crc32.o
CC      lib/efi_loader/testapp.o
CC      lib/ctype.o
CC      lib/div64.o
CC      lib/hang.o
CC      lib/efi_loader/dbginfodump.o
CC      lib/linux_compat.o
CC      lib/linux_string.o
AR      lib/efi_loader/built-in.a
CC      lib/lmb.o
CC      lib/membuf.o
LD      lib/efi_loader/helloworld_efi.so
LD      lib/efi_loader/smbiosdump_efi.so
LD      lib/efi_loader/initrddump_efi.so
LD      lib/efi_loader/dtbdump_efi.so
CC      lib/slre.o
LD      lib/efi_loader/testapp_efi.so
CC      lib/string.o
LD      lib/efi_loader/dbginfodump_efi.so
OBJCOPY lib/efi_loader/helloworld.efi
OBJCOPY lib/efi_loader/smbiosdump.efi
OBJCOPY lib/efi_loader/initrddump.efi
OBJCOPY lib/efi_loader/dtbdump.efi
OBJCOPY lib/efi_loader/testapp.efi
OBJCOPY lib/efi_loader/dbginfodump.efi
CC      lib/tables_csum.o
CC      lib/time.o
CC      lib/hexdump.o
CC      lib/uuid.o
CC      lib/rand.o
CC      lib/panic.o
CC      lib/vsprintf.o
CC      lib/strto.o
CC      lib/abuf.o
CC      lib/alist.o
CC      lib/date.o
CC      lib/rtc-lib.o
CC      lib/elf.o
AR      lib/built-in.a
AR      examples/built-in.a
LD      u-boot
OBJCOPY u-boot.srec
OBJCOPY u-boot-nodtb.bin
SYM     u-boot.sym
RELOC   u-boot-nodtb.bin
COPY    u-boot.bin
DTC     arch/arm/dts/bcm2835-rpi-a.dtb
DTC     arch/arm/dts/bcm2835-rpi-a-plus.dtb
DTC     arch/arm/dts/bcm2835-rpi-b.dtb
DTC     arch/arm/dts/bcm2835-rpi-b-plus.dtb
DTC     arch/arm/dts/bcm2835-rpi-b-rev2.dtb
DTC     arch/arm/dts/bcm2835-rpi-cm1-io1.dtb
DTC     arch/arm/dts/bcm2835-rpi-zero.dtb
DTC     arch/arm/dts/bcm2835-rpi-zero-w.dtb
DTC     arch/arm/dts/bcm2836-rpi-2-b.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-a-plus.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-b.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-b-plus.dtb
DTC     arch/arm/dts/bcm2837-rpi-cm3-io3.dtb
DTC     arch/arm/dts/bcm2711-rpi-4-b.dtb
COPY    dts/dt.dtb
OFCHK   .config
```

Verify Generated Device Tree Binary

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build$ grep CONFIG_DEFAULT_DEVICE_TREE .config
CONFIG_DEFAULT_DEVICE_TREE="bcm2837-rpi-3-b"
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build$ find . -name 'bcm2837-rpi-3-b.dtb'
./arch/arm/dts/bcm2837-rpi-3-b.dtb
```
---

## 6. Collect Build Outputs and Raspberry Pi Firmware


Create Working Directory and Copy U-Boot Artifacts

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ mkdir -p rpi3-uboot-work
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ cd rpi3-uboot-work
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build/u-boot.bin .
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build/arch/arm/dts/bcm2837-rpi-3-b.dtb .
```

Clone Official Raspberry Pi Firmware

```bash
sandeep@sandeep-VirtualBox:~$ cd ~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git clone --depth=1 --single-branch --branch master https://github.com/raspberrypi/firmware.git
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/firmware$ ls
boot  extra  modules  README.md
```

Copy Required Firmware Files

```bash 
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ../firmware/boot/bootcode.bin . sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ../firmware/boot/start.elf . sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ../firmware/boot/fixup.dat . sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cp ../firmware/boot/overlays/disable-bt.dtbo . 
```

Create config.txt

The disable-bt overlay disables Bluetooth UART usage so that UART0 (PL011) is routed to the GPIO header as the primary serial console.
```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cat > config.txt <<'EOF'
enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt
EOF
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ cat config.txt
enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt
```

Verify All Boot Files

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ ls -lh
total 3.6M
-rw-rw-r-- 1 sandeep sandeep  24K Dec 14 23:22 bcm2837-rpi-3-b.dtb
-rw-rw-r-- 1 sandeep sandeep  52K Dec 14 23:28 bootcode.bin
-rw-rw-r-- 1 sandeep sandeep   66 Dec 14 23:33 config.txt
-rw-rw-r-- 1 sandeep sandeep 1.1K Dec 14 23:30 disable-bt.dtbo
-rw-rw-r-- 1 sandeep sandeep 7.1K Dec 14 23:29 fixup.dat
-rw-rw-r-- 1 sandeep sandeep 2.9M Dec 14 23:29 start.elf
-rwxrwxr-x 1 sandeep sandeep 646K Dec 14 23:20 u-boot.bin
```
---

## 7. Prepare the SD Card

Warning: Partitioning and formatting commands erase the target block device. Always verify the device node (/dev/sdb in this setup) using lsblk or dmesg before proceeding.
```bash

Identify target SD card device

lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE,MOUNTPOINTS
sudo dmesg | tail -40

Create MBR partition table and primary FAT32 partition

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo parted /dev/sdb --script mklabel msdos mkpart primary fat32 1MiB 100%

Format as FAT32

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo mkfs.vfat -F 32 /dev/sdb
mkfs.fat 4.2 (2021-01-31)
mkfs.vfat: Partitions or virtual mappings on device '/dev/sdb', not making filesystem (use -I to override)
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo mkfs.vfat -F 32 -I /dev/sdb
mkfs.fat 4.2 (2021-01-31)

Mount and copy boot artifacts

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo mkdir -p /mnt/boot
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo mount /dev/sdb /mnt/boot
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo cp bootcode.bin start.elf fixup.dat bcm2837-rpi-3-b.dtb u-boot.bin config.txt /mnt/boot/
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo mkdir /mnt/boot/overlays
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo cp disable-bt.dtbo /mnt/boot/overlays/

Verify directory layout on SD card

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ find /mnt/boot -maxdepth 2 -type f -printf '%P\n' | sort
bcm2837-rpi-3-b.dtb
bootcode.bin
config.txt
fixup.dat
overlays/disable-bt.dtbo
start.elf
u-boot.bin

Flush buffers and unmount safely

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sync
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/rpi3-uboot-work$ sudo umount /mnt/boot
```
---

## 8. Connect Serial Console & Verify Hardware Bring-up


UART Wiring (3.3 V USB-to-TTL)

Caution: Do not use RS-232 adapters or 5 V TTL signals on the Raspberry Pi GPIO header, and leave the adapter's VCC pin disconnected.

USB-to-TTL Adapter	Raspberry Pi 3 Model B
GND	Physical Pin 6 (GND)
TXD	Physical Pin 10 (GPIO15 / RXD)
RXD	Physical Pin 8 (GPIO14 / TXD)
VCC	Do not connect


Launch Serial Terminal (minicom)

```text
sandeep@sandeep-VirtualBox:~$ minicom
Welcome to minicom 2.8
OPTIONS: I18n
Port /dev/ttyUSB0, 09:40:51
Press CTRL-A Z for help on special keys
```
(To exit minicom, press Ctrl+A, then Ctrl+X.)

U-Boot Serial Console Capture (Uboot-bootflow-minicom.png)

```text
U-Boot 2026.07 (Dec 14 2026 - 23:03:54 +0530)
DRAM:  948 MiB
RPI 3 Model B (0xa02082)
Core:  68 devices, 13 uclasses, devicetree: board
MMC:   mmc@7e202000: 0, mmc@7e300000: 1
Loading Environment from FAT... ** No partition table - mmc 0 **
In:    serial,usbkbd
Out:   serial,vidconsole
Err:   serial,vidconsole
Net:   No ethernet found.
starting USB...
USB DWC2
Bus usb@7e980000: 3 USB Device(s) found
scanning usb for storage devices ... 0 Storage Device(s) found
Hit any key to stop autoboot: 0
U-Boot>
U-Boot> version
U-Boot 2026.07 (Dec 14 2026 - 23:03:54 +0530)
aarch64-linux-gcc.br_real (Buildroot 2021.11-12449-g1bef613319) 13.3.0
GNU ld (GNU Binutils) 2.41
U-Boot> bdinfo
boot_params = 0x0000000000000100
DRAM bank   = 0x0000000000000000
-> start    = 0x0000000000000000
-> size     = 0x000000003b400000
flashstart  = 0x0000000000000000
flashsize   = 0x0000000000000000
flashoffset = 0x0000000000000000
baudrate    = 115200 bps
relocaddr   = 0x000000003b353000
reloc off   = 0x000000003b2d3000
Build       = 64-bit
current eth = smsc95xx_eth
ethaddr     = b8:27:eb:43:83:22
IP addr     = 
fdt_blob    = 0x000000003af49960
Video       = hdmi@7e902000 active
FB base     = 0x000000003eaf0000
FB size     = 656x416x32
Video       = framebuffer@3eaf0000 inactive
lmb_dump_all:
memory.count = 0x1
memory[0]      [0x0-0x3b3fffff], 0x3b400000 bytes, flags: none
reserved.count = 0x4
reserved[0]    [0x0-0xfff], 0x1000 bytes, flags: no-overwrite
reserved[1]    [0x39c00000-0x39c00fff], 0x1000 bytes, flags: no-notify, no-overwrite
reserved[2]    [0x39f19000-0x39f48fff], 0x30000 bytes, flags: no-notify, no-overwrite
reserved[3]    [0x39f49950-0x3b3fffff], 0x14b66b0 bytes, flags: no-overwrite
devicetree  = board
arch_number = 0x0000000000000000
TLB addr    = 0x000000003b3f0000
irq_sp      = 0x000000003af49950
sp start    = 0x000000003af49950
Early malloc usage: 810 / 2000
U-Boot> printenv
arch=arm
baudrate=115200
board=rpi
board_name=3 Model B
board_rev=0x8
board_rev_scheme=1
board_revision=0xA02082
boot_targets=mmc usb pxe dhcp
bootcmd=bootflow scan
bootdelay=2
bootm_size=0x20000000
bootp_arch=b
bootp_vci=PXEClient:Arch:0000b:UNDI:003000
cpu=armv8
dhcpuboot=usb start; dhcp u-boot.uimg; bootm
ethact=smsc95xx_eth
ethaddr=b8:27:eb:43:83:22
fdt_addr=3af49960
fdt_addr_r=0x05600000
fdtcontroladdr=3af49960
fdtfile=broadcom/bcm2837-rpi-3-b.dtb
kernel_addr_r=0x00080000
kernel_comp_addr_r=0x02000000
kernel_comp_size=0x03400000
loadaddr=0x1000000
preboot=usb start
pxefile_addr_r=0x05500000
ramdisk_addr_r=0x05700000
scriptaddr=0x05400000
serial#=000000000b438322
soc=bcm283x
stderr=serial,vidconsole
stdin=serial,usbkbd
stdout=serial,vidconsole
usb_ignorelist=0x1050:*,
usbethaddr=b8:27:eb:43:83:22
vendor=raspberrypi
Environment size: 832/16380 bytes
U-Boot> help
?         - alias for 'help'
[         - alias for 'test'
base      - print or set address offset
bdinfo    - print Board Info structure
blkcache  - block cache diagnostics and control
boot      - boot default, i.e., run 'bootcmd'
bootd     - boot default, i.e., run 'bootcmd'
bootefi   - Boots an EFI payload from memory
bootelf   - Boot from an ELF image in memory
bootflow  - Boot flows
booti     - boot Linux kernel 'Image' format from memory
bootm     - boot application image from memory
bootp     - boot image via network using BOOTP/TFTP protocol
bootvx    - Boot vxWorks from an ELF image
cls       - clear screen
cmp       - memory compare
coninfo   - print console devices and information
cp        - memory copy
crc32     - checksum calculation
cyclic    - Cyclic
dhcp      - boot image via network using DHCP/TFTP protocol
dm        - Driver model low level access
echo      - echo args to console
editenv   - edit environment variable
eficonfig - provide menu-driven UEFI variable maintenance interface
efidebug  - Configure UEFI environment
env       - environment handling commands
exit      - exit script
ext2load  - load binary file from a Ext2 filesystem
ext2ls    - list files in a directory (default /)
ext4load  - load binary file from a Ext4 filesystem
ext4ls    - list files in a directory (default /)
ext4size  - determine a file's size
false     - do nothing, unsuccessfully
fatinfo   - print information about filesystem
fatload   - load binary file from a dos filesystem
fatls     - list files in a directory (default /)
fatmkdir  - create a directory
fatrm     - delete a file
fatsize   - determine a file's size
fatwrite  - write file into a dos filesystem
fdt       - flattened device tree utility commands
fstype    - Look up a filesystem type
fstypes   - List supported filesystem types
fsuuid    - Look up a filesystem UUID
go        - start application at address 'addr'
gpio      - query and control gpio pins
gzwrite   - unzip and write memory to block device
help      - print command description/usage
iminfo    - print header information for application image
imxtract  - extract a part of a multi-image
itest     - return true/false on integer compare
lcdputs   - print string on video framebuffer
ln        - Create a symbolic link
load      - load binary file from a filesystem
loadb     - load binary file over serial line (kermit mode)
loads     - load S-Record file over serial line
loadx     - load binary file over serial line (xmodem mode)
loady     - load binary file over serial line (ymodem mode)
loop      - infinite loop on address range
ls        - list files in a directory (default /)
lzmadec   - lzma uncompress a memory region
md        - memory display
mdio      - MDIO utility commands
mii       - MII utility commands
mkdir     - create a directory
mm        - memory modify (auto-incrementing address)
mmc       - MMC sub system
mmcinfo   - display MMC info
mv        - rename/move a file/directory
mw        - memory write (fill)
net       - NET sub-system
nm        - memory modify (constant address)
panic     - Panic with optional message
part      - disk partition related commands
ping      - send ICMP ECHO_REQUEST to network host
pinmux    - show pin-controller muxing
printenv  - print environment variables
pxe       - get and boot from pxe files
random    - fill memory with random pattern
reset     - Perform RESET of the CPU
rm        - delete a file
run       - run commands in an environment variable
save      - save file to a filesystem
saveenv   - save environment variables to persistent storage
setcurs   - set cursor position within screen
setenv    - set environment variables
setexpr   - set environment variable as the result of eval expression
showvar   - print local hushshell variables
size      - determine a file's size
sleep     - delay execution for some time
source    - run script from memory
test      - minimal test like /bin/sh
tftpboot  - load file via network using TFTP protocol
true      - do nothing, successfully
unlz4     - lz4 uncompress a memory region
unzip     - unzip a memory region
usb       - USB sub-system
usbboot   - boot from USB device
version   - print monitor, compiler and linker version
U-Boot>
```
---

## 9. Capture Reproducible Build Information & Clean Build Log

### Generate `build-info.txt`

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$
{
    echo "U-Boot revision:"
    git describe --tags --always
    git log -1 --oneline

    echo
    echo "Compiler:"
    aarch64-linux-gcc --version

    echo
    echo "Architecture:"
    echo "$ARCH"

    echo
    echo "Cross compiler:"
    echo "$CROSS_COMPILE"

    echo
    echo "Build configuration:"
    grep CONFIG_DEFAULT_DEVICE_TREE build/.config

    echo
    echo "Build outputs:"
    file build/u-boot.bin
    file build/arch/arm/dts/bcm2837-rpi-3-b.dtb
} 2>&1 | tee ../build-info.txt


Output (build-info.txt):
text
U-Boot revision:
v2026.07
ece349ad Prepare v2026.07

Compiler:
aarch64-linux-gcc.br_real (Buildroot 2021.11-12449-g1bef613319) 13.3.0
Copyright (C) 2023 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

Architecture:
arm64

Cross compiler:
aarch64-linux-

Build configuration:
CONFIG_DEFAULT_DEVICE_TREE="bcm2837-rpi-3-b"

Build outputs:
build/u-boot.bin: PCX ver. 2.5 image data bounding box [8223, 54531] -, 20-bit uncompressed
build/arch/arm/dts/bcm2837-rpi-3-b.dtb: Device Tree Blob version 17, size=24104, boot CPU=0, string block size=1844, DT structure block size=18092
Use code with caution.

Generate Clean Build Log (uboot-build.log)

bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ make O=build clean
make[1]: Entering directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'
  CLEAN   dts/../arch/arm/dts
  CLEAN   dts
  CLEAN   lib/efi_loader
  CLEAN   tools
  CLEAN   include/autoconf.mk include/autoconf.mk.dep include/bmp_logo.h include/bmp_logo_data.h include/config.h include/generated/env.in include/generated/env.txt drivers/video/u_boot_logo.bmp.S u-boot u-boot-nodtb.bin u-boot.bin u-boot.cfg u-boot.lds u-boot.map u-boot.srec u-boot.sym System.map
make[1]: Leaving directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot$ make O=build rpi_3_defconfig
make[1]: Entering directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'
  HOSTCC  scripts/basic/fixdep
  GEN     Makefile
  HOSTCC  scripts/kconfig/conf.o
  YACC    scripts/kconfig/zconf.tab.[ch]
  LEX     scripts/kconfig/zconf.lex.c
  HOSTCC  scripts/kconfig/zconf.tab.o
  HOSTLD  scripts/kconfig/conf
#
# configuration written to .config
#
make[1]: Leaving directory '/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build'

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/u-boot/build$ make -j$(nproc) 2>&1 | tee ../../uboot-build.log
  GEN     Makefile
scripts/kconfig/conf  --syncconfig Kconfig
  UPD     include/config.h
  CFG     u-boot.cfg
  GEN     include/autoconf.mk.dep
  GEN     include/autoconf.mk
  GEN     Makefile
  UPD     include/generated/timestamp_autogenerated.h
  ENVC    include/generated/env.txt
  HOSTCC  scripts/dtc/dtc.o
  HOSTCC  scripts/dtc/flattree.o
  HOSTCC  scripts/dtc/fstree.o
  Using .. as source for U-Boot
  HOSTCC  scripts/dtc/data.o
  HOSTCC  scripts/dtc/livetree.o
  ENVP    include/generated/env.in
  ENVT    include/generated/environment.h
  HOSTCC  scripts/dtc/treesource.o
  HOSTCC  scripts/dtc/srcpos.o
  HOSTCC  scripts/dtc/checks.o
  HOSTCC  scripts/dtc/util.o
  LEX     scripts/dtc/dtc-lexer.lex.c
  YACC    scripts/dtc/dtc-parser.tab.[ch]
  HOSTCC  scripts/dtc/libfdt/fdt.o
  HOSTCC  scripts/dtc/libfdt/fdt_ro.o
  HOSTCC  scripts/dtc/libfdt/fdt_wip.o
  HOSTCC  scripts/dtc/libfdt/fdt_sw.o
  HOSTCC  scripts/dtc/libfdt/fdt_rw.o
  HOSTCC  scripts/dtc/libfdt/fdt_strerror.o
  HOSTCC  scripts/dtc/libfdt/fdt_empty_tree.o
  HOSTCC  scripts/dtc/libfdt/fdt_addresses.o
  HOSTCC  scripts/dtc/libfdt/fdt_overlay.o
  HOSTCC  scripts/dtc/fdtoverlay.o
  HOSTCC  scripts/dtc/dtc-lexer.lex.o
  HOSTCC  scripts/dtc/dtc-parser.tab.o
  HOSTLD  scripts/dtc/fdtoverlay
  HOSTLD  scripts/dtc/dtc
  CC      lib/asm-offsets.s
  CC      arch/arm/lib/asm-offsets.s
  LDS     u-boot.lds
  AR      tools/built-in.a
  HOSTCC  tools/gen_eth_addr
  HOSTCC  tools/bmp_logo
  HOSTCC  tools/gen_ethaddr_crc.o
  WRAP    tools/generated/lib/crc8.c
  HOSTCC  tools/img2srec
  HOSTCC  tools/mkenvimage.o
  HOSTCC  tools/os_support.o
  WRAP    tools/generated/lib/crc32.c
  HOSTCC  tools/aisimage.o
  HOSTCC  tools/amlimage.o
  HOSTCC  tools/atmelimage.o
  HOSTCC  tools/fit_common.o
  HOSTCC  tools/fit_image.o
  HOSTCC  tools/image-host.o
  WRAP    tools/generated/boot/image-fit.c
  HOSTCC  tools/image-sig-host.o
  WRAP    tools/generated/boot/image-fit-sig.c
  WRAP    tools/generated/boot/image-cipher.c
  WRAP    tools/generated/boot/fdt_region.c
  WRAP    tools/generated/boot/bootm.c
  HOSTCC  tools/generated/lib/crc32.o
  HOSTCC  tools/default_image.o
  WRAP    tools/generated/lib/fdtdec_common.c
  WRAP    tools/generated/lib/fdtdec.c
  WRAP    tools/generated/boot/image.c
  WRAP    tools/generated/boot/image-host.c
  HOSTCC  tools/imagetool.o
  HOSTCC  tools/imximage.o
  HOSTCC  tools/imx8image.o
  HOSTCC  tools/imx8mimage.o
  HOSTCC  tools/kwbimage.o
  WRAP    tools/generated/lib/md5.c
  HOSTCC  tools/lpc32xximage.o
  HOSTCC  tools/mxsimage.o
  HOSTCC  tools/omapimage.o
  HOSTCC  tools/pblimage.o
  HOSTCC  tools/pbl_crc32.o
  HOSTCC  tools/renesas_spkgimage.o
  HOSTCC  tools/sfspl.o
  HOSTCC  tools/vybridimage.o
  HOSTCC  tools/stm32image.o
  WRAP    tools/generated/lib/rc4.c
  HOSTCC  tools/rkcommon.o
  HOSTCC  tools/rkimage.o
  HOSTCC  tools/rksd.o
  HOSTCC  tools/rkspi.o
  HOSTCC  tools/socfpgaimage.o
  HOSTCC  tools/sunxi_egon.o
  WRAP    tools/generated/lib/crc16-ccitt.c
  WRAP    tools/generated/lib/hash-checksum.c
  WRAP    tools/generated/lib/sha1.c
  WRAP    tools/generated/lib/sha256.c
  WRAP    tools/generated/lib/sha256_common.c
  WRAP    tools/generated/lib/sha512.c
  WRAP    tools/generated/common/hash.c
  HOSTCC  tools/ublimage.o
  HOSTCC  tools/zynqimage.o
  HOSTCC  tools/zynqmpimage.o
  HOSTCC  tools/zynqmpbif.o
  WRAP    tools/generated/lib/fdt-libcrypto.c
  HOSTCC  tools/libfdt/fdt.o
  HOSTCC  tools/sunxi_toc0.o
  HOSTCC  tools/libfdt/fdt_ro.o
  HOSTCC  tools/libfdt/fdt_wip.o
  HOSTCC  tools/libfdt/fdt_sw.o
  HOSTCC  tools/libfdt/fdt_rw.o
  HOSTCC  tools/libfdt/fdt_strerror.o
  HOSTCC  tools/libfdt/fdt_empty_tree.o
  HOSTCC  tools/libfdt/fdt_addresses.o
  HOSTCC  tools/libfdt/fdt_overlay.o
  HOSTCC  tools/gpimage.o
  HOSTCC  tools/gpimage-common.o
  HOSTCC  tools/mtk_image.o
  HOSTCC  tools/mtk_nand_headers.o
  WRAP    tools/generated/lib/ecdsa/ecdsa-libcrypto.c
  WRAP    tools/generated/lib/rsa/rsa-sign.c
  WRAP    tools/generated/lib/rsa/rsa-verify.c
  WRAP    tools/generated/lib/rsa/rsa-mod-exp.c
  WRAP    tools/generated/lib/aes/aes-encrypt.c
  HOSTCC  tools/dumpimage.o
  WRAP    tools/generated/lib/aes/aes-decrypt.c
  HOSTCC  tools/generated/boot/image-fit.o
  HOSTCC  tools/generated/boot/image-fit-sig.o
  HOSTCC  tools/generated/boot/image-cipher.o
  HOSTCC  tools/generated/boot/fdt_region.o
  HOSTCC  tools/generated/boot/bootm.o
  HOSTCC  tools/generated/lib/fdtdec_common.o
  HOSTCC  tools/generated/lib/fdtdec.o
  HOSTCC  tools/generated/boot/image.o
  HOSTCC  tools/generated/boot/image-host.o
  HOSTCC  tools/generated/lib/md5.o
  HOSTCC  tools/generated/lib/crc16-ccitt.o
  HOSTCC  tools/generated/lib/rc4.o
  HOSTCC  tools/generated/lib/hash-checksum.o
  HOSTCC  tools/generated/lib/sha1.o
  HOSTCC  tools/generated/lib/sha256.o
  HOSTCC  tools/generated/lib/sha256_common.o
  HOSTCC  tools/generated/lib/sha512.o
  HOSTCC  tools/generated/common/hash.o
  HOSTCC  tools/generated/lib/fdt-libcrypto.o
  HOSTCC  tools/generated/lib/ecdsa/ecdsa-libcrypto.o
  HOSTCC  tools/generated/lib/rsa/rsa-sign.c
  HOSTCC  tools/generated/lib/rsa/rsa-verify.o
  HOSTCC  tools/generated/lib/rsa/rsa-mod-exp.o
  HOSTCC  tools/generated/lib/aes/aes-encrypt.o
  HOSTCC  tools/generated/lib/aes/aes-decrypt.o
  HOSTCC  tools/mkimage.o
  HOSTCC  tools/fit_info.o
  HOSTCC  tools/fdt_add_pubkey.o
  WRAP    tools/generated/boot/image-pre-load.c
  HOSTCC  tools/preload_check_sign.o
  HOSTCC  tools/proftool.o
  WRAP    tools/generated/lib/abuf.c
  HOSTCC  tools/relocate-rela
  HOSTCC  tools/fdtgrep.o
  HOSTCC  tools/spl_size_limit
  WRAP    tools/generated/lib/uuid.c
tools/bmp_logo --gen-info ../tools/logos/denx.bmp > include/bmp_logo.h
  HOSTCC  tools/mkeficapsule.o
tools/bmp_logo --gen-bmp ../tools/logos/denx.bmp > include/bmp_logo_data.h
  HOSTCC  tools/generated/lib/crc8.o
  HOSTLD  tools/mkenvimage
  HOSTLD  tools/dumpimage
  HOSTLD  tools/mkimage
  HOSTLD  tools/fit_info
  HOSTLD  tools/fdt_add_pubkey
  HOSTCC  tools/generated/boot/image-pre-load.o
  HOSTCC  tools/generated/lib/abuf.o
  HOSTLD  tools/fdtgrep
  HOSTCC  tools/generated/lib/uuid.o
  HOSTLD  tools/gen_ethaddr_crc
  HOSTLD  tools/preload_check_sign
  HOSTLD  tools/proftool
  HOSTLD  tools/mkeficapsule
  AR      arch/arm/cpu/built-in.a
  AS      arch/arm/cpu/armv8/start.o
  CC      arch/arm/cpu/armv8/cpu.o
  CC      arch/arm/cpu/armv8/generic_timer.o
  AR      arch/arm/lib/lib.a
  CC      arch/arm/lib/image.o
  CC      arch/arm/cpu/armv8/cache_v8.o
  CC      arch/arm/lib/bootm.o
  AS      arch/arm/cpu/armv8/cache.o
  AS      arch/arm/cpu/armv8/exceptions.o
  AS      arch/arm/lib/crt0_64.o
  CC      arch/arm/cpu/armv8/exception_level.o
  AS      arch/arm/lib/setjmp_aarch64.o
  AS      arch/arm/lib/relocate_64.o
Use code with caution.
CC      arch/arm/lib/bootm-fdt.o
CC      arch/arm/lib/bdinfo.o
CC      arch/arm/mach-bcm283x/init.o
CC      arch/arm/lib/sections.o
CC      board/raspberrypi/rpi/rpi.o
AS      arch/arm/cpu/armv8/tlb.o
CC      arch/arm/mach-bcm283x/reset.o
CC      arch/arm/lib/stack.o
AS      arch/arm/cpu/armv8/transition.o
CC      arch/arm/cpu/armv8/fwcall.o
CC      arch/arm/lib/gic-v2.o
CC      arch/arm/mach-bcm283x/mbox.o
CC      arch/arm/cpu/armv8/cpu-dt.o
AS      board/raspberrypi/rpi/lowlevel_init.o
CC      arch/arm/mach-bcm283x/msg.o
AR      board/raspberrypi/rpi/built-in.a
CC      arch/arm/lib/interrupts_64.o
CC      arch/arm/lib/reset.o
CC      arch/arm/cpu/armv8/sysinfo.o
CC      arch/arm/mach-bcm283x/phys2bus.o
CC      arch/arm/lib/cache.o
AR      arch/arm/mach-bcm283x/built-in.a
CC      arch/arm/lib/psci-dt.o
CC      boot/bootm.o
AR      arch/arm/cpu/armv8/built-in.a
CC      boot/bootm_os.o
AR      cmd/arm/built-in.a
AR      arch/arm/lib/built-in.a
CC      cmd/boot.o
CC      common/init/board_init.o
CC      cmd/bootm.o
AR      common/init/built-in.a
CC      common/main.o
CC      boot/pxe_utils.o
CC      cmd/help.o
CC      common/memtop.o
CC      boot/image.o
CC      common/exports.o
CC      cmd/panic.o
CC      cmd/version.o
CC      common/cli_getch.o
CC      common/cli_simple.o
CC      cmd/blk_common.o
CC      boot/image-board.o
CC      cmd/bootflow.o
CC      cmd/source.o
CC      common/cli_readline.o
CC      boot/bootdev-uclass.o
CC      cmd/bdinfo.o
CC      disk/part.o
CC      common/cli_hush.o
CC      cmd/blkcache.o
CC      boot/bootflow.o
CC      cmd/bootefi.o
CC      disk/disk-uclass.o
CC      cmd/booti.o
CC      disk/part_dos.o
CC      cmd/cls.o
CC      common/autoboot.o
CC      boot/bootmeth-uclass.o
CC      disk/part_iso.o
CC      cmd/console.o
CC      cmd/dm.o
CC      common/version.o
CC      disk/part_efi.o
CC      common/board_f.o
CC      boot/bootstd-uclass.o
CC      cmd/cyclic.o
CC      cmd/echo.o
CC      boot/bootmeth_extlinux.o
CC      common/board_r.o
CC      cmd/efidebug.o
AR      disk/built-in.a
CC      boot/bootmeth_pxe.o
CC      drivers/block/blk-uclass.o
CC      common/miiphyutil.o
CC      boot/bootmeth_efi.o
CC      drivers/block/blkcache.o
CC      cmd/efi_common.o
CC      boot/bootmeth_script.o
CC      common/usb.o
AR      drivers/block/built-in.a
CC      cmd/eficonfig.o
CC      drivers/core/device.o
CC      boot/bootmeth_efi_mgr.o
CC      common/usb_hub.o
CC      boot/fdt_support.o
CC      drivers/core/fdtaddr.o
CC      cmd/elf.o
CC      common/usb_storage.o
CC      drivers/core/lists.o
CC      cmd/exit.o
CC      drivers/core/root.o
CC      cmd/ext4.o
CC      cmd/ext2.o
CC      boot/fdt_simplefb.o
CC      drivers/core/uclass.o
CC      cmd/fat.o
CC      common/iomux.o
CC      boot/image-fdt.o
CC      cmd/fdt.o
CC      common/splash.o
AR      boot/built-in.a
CC      common/menu.o
CC      drivers/core/util.o
AR      drivers/usb/cdns3/built-in.a
CC      cmd/fs.o
CC      drivers/core/tag.o
CC      cmd/gpio.o
CC      common/usb_kbd.o
CC      cmd/itest.o
CC      drivers/core/devres.o
CC      cmd/load.o
CC      cmd/mem.o
CC      drivers/core/device-remove.o
CC      common/console.o
CC      cmd/mii.o
CC      drivers/core/simple-bus.o
CC      cmd/mdio.o
CC      cmd/sleep.o
CC      common/dlmalloc.o
CC      drivers/core/dump.o
CC      drivers/dfu/dfu.o
CC      cmd/mmc.o
CC      drivers/core/of_extra.o
CC      common/malloc_simple.o
CC      drivers/core/ofnode.o
CC      drivers/dfu/dfu_mmc.o
CC      common/cyclic.o
CC      cmd/net.o
CC      common/event.o
CC      drivers/dfu/dfu_alt.o
CC      cmd/net-common.o
CC      common/hash.o
AR      drivers/dfu/built-in.a
CC      drivers/gpio/gpio-uclass.o
CC      cmd/nvedit.o
CC      drivers/core/read_extra.o
CC      common/memsize.o
CC      drivers/core/ofnode_graph.o
CC      common/stdio.o
CC      cmd/nvedit_efi.o
AR      drivers/core/built-in.a
CC      cmd/part.o
CC      drivers/gpio/bcm2835_gpio.o
CC      common/cli.o
CC      cmd/pinmux.o
CC      cmd/pxe.o
AR      drivers/gpio/built-in.a
AR      drivers/i2c/built-in.a
CC      drivers/input/key_matrix.o
CC      common/command.o
CC      drivers/input/input.o
CC      cmd/setexpr.o
CC      drivers/input/keyboard-uclass.o
CC      cmd/test.o
CC      common/s_record.o
AR      drivers/input/built-in.a
CC      cmd/unlz4.o
CC      drivers/mmc/mmc.o
CC      common/xyzModem.o
CC      cmd/unzip.o
AR      drivers/mtd/nand/built-in.a
AR      drivers/mtd/onenand/built-in.a
AR      drivers/mtd/spi/built-in.a
AR      drivers/mtd/built-in.a
CC      cmd/lzmadec.o
AR      drivers/net/airoha/built-in.a
AR      drivers/net/mscc_eswitch/built-in.a
AR      drivers/net/phy/mediatek/built-in.a
AR      drivers/net/phy/airoha/built-in.a
CC      drivers/net/phy/phy.o
AR      common/built-in.a
CC      cmd/usb.o
AR      drivers/pinctrl/nxp/built-in.a
CC      drivers/pinctrl/broadcom/pinctrl-bcm283x.o
AR      drivers/pinctrl/broadcom/built-in.a
CC      drivers/pinctrl/pinctrl-uclass.o
CC      cmd/disk.o
CC      drivers/mmc/mmc-uclass.o
AR      drivers/net/phy/built-in.a
CC      cmd/video.o
AR      drivers/pinctrl/built-in.a
AR      drivers/net/qe/built-in.a
AR      drivers/net/ti/built-in.a
AR      drivers/net/built-in.a
AR      drivers/power/pmic/built-in.a
CC      drivers/mmc/mmc_bootdev.o
AR      drivers/power/regulator/built-in.a
CC      drivers/serial/serial-uclass.o
AR      drivers/power/built-in.a
CC      cmd/fs_uuid.o
CC      drivers/mmc/mmc_write.o
CC      cmd/ximg.o
CC      drivers/usb/common/common.o
CC      drivers/mmc/sdhci.o
CC      drivers/serial/serial_pl01x.o
AR      cmd/built-in.a
AR      drivers/usb/dwc3/built-in.a
CC      drivers/usb/common/dwc2_core.o
CC      drivers/sysinfo/sysinfo-uclass.o
AR      drivers/usb/common/built-in.a
CC      drivers/sysinfo/smbios.o
CC      drivers/serial/serial_bcm283x_mu.o
AR      drivers/video/ti/built-in.a
AR      drivers/video/imx/built-in.a
AR      drivers/video/bridge/built-in.a
AR      drivers/video/sunxi/built-in.a
CC      drivers/mmc/bcm2835_sdhci.o
AR      drivers/video/tegra/built-in.a
CC      drivers/video/backlight-uclass.o
CC      drivers/serial/serial_bcm283x_pl011.o
AR      drivers/sysinfo/built-in.a
AR      drivers/bus/built-in.a
AR      drivers/ata/built-in.a
CC      drivers/video/console_normal.o
CC      drivers/mmc/bcm2835_sdhost.o
AR      drivers/serial/built-in.a
AR      drivers/cache/built-in.a
CC      drivers/video/console_core.o
AR      drivers/usb/emul/built-in.a
CC      drivers/video/video-uclass.o
CC      drivers/usb/eth/usb_ether.o
CC      drivers/video/vidconsole-uclass.o
AR      drivers/mmc/built-in.a
CC      drivers/cpu/cpu-uclass.o
CC      drivers/usb/eth/smsc95xx.o
CC      drivers/usb/eth/lan7x.o
CC      drivers/cpu/bcm283x_cpu.o
CC      drivers/video/video_bmp.o
AR      drivers/crypto/aes/built-in.a
CC      drivers/cpu/armv8_cpu.o
AR      drivers/crypto/rsa_mod_exp/built-in.a
CC      drivers/crypto/fsl/sec.o
CC      drivers/video/panel-uclass.o
AR      drivers/cpu/built-in.a
CC      drivers/usb/eth/lan78xx.o
CC      drivers/misc/irq-uclass.o
AR      drivers/crypto/fsl/built-in.a
AR      drivers/crypto/hash/built-in.a
AR      drivers/crypto/aspeed/built-in.a
CC      drivers/video/simple_panel.o
AR      drivers/crypto/nuvoton/built-in.a
AR      drivers/crypto/tegra/built-in.a
AR      drivers/crypto/built-in.a
AR      drivers/rtc/built-in.a
AR      drivers/misc/built-in.a
AR      drivers/scsi/built-in.a
AR      drivers/usb/eth/built-in.a
TTF     drivers/video/u_boot_logo.bmp.S
AR      drivers/sound/built-in.a
AR      drivers/spmi/built-in.a
AR      drivers/watchdog/built-in.a
AR      drivers/mailbox/built-in.a
CC      drivers/usb/host/usb-uclass.o
CC      drivers/video/bcm2835.o
AR      drivers/mfd/built-in.a
AR      drivers/memory/built-in.a
AR      drivers/pwm/built-in.a
AR      drivers/reset/built-in.a
AR      drivers/iommu/built-in.a
AS      drivers/video/u_boot_logo.bmp.o
AR      drivers/smem/built-in.a
AR      drivers/thermal/built-in.a
CC      drivers/usb/host/usb_bootdev.o
AR      drivers/video/built-in.a
AR      drivers/axi/built-in.a
AR      drivers/soc/built-in.a
AR      drivers/ufs/built-in.a
AR      drivers/built-in.a
CC      drivers/usb/host/dwc2.o
AR      drivers/usb/isp1760/built-in.a
AR      drivers/usb/mtu3/built-in.a
AR      drivers/usb/phy/built-in.a
AR      drivers/usb/tcpm/built-in.a
AR      drivers/usb/ulpi/built-in.a
AR      drivers/usb/musb-new/built-in.a
CC      env/common.o
CC      env/env.o
CC      fs/ext4/ext4fs.o
CC      env/attr.o
CC      fs/ext4/ext4_common.o
AR      drivers/usb/host/built-in.a
CC      fs/ext4/dev.o
CC      lib/efi_driver/efi_uclass.o
CC      env/flags.o
CC      env/callback.o
CC      env/fat.o
CC      lib/efi_driver/efi_block_device.o
CC      fs/fat/fat_write.o
AR      fs/ext4/built-in.a
CC      fs/fs.o
AR      env/built-in.a
CC      net/arp.o
AR      lib/efi_driver/built-in.a
CC      lib/efi_loader/efi_bootmgr.o
CC      net/bootp.o
CC      net/net.o
CC      net/ping.o
CC      lib/efi_loader/efi_bootbin.o
CC      lib/lzma/LzmaDec.o
CC      net/tftp.o
CC      lib/efi_loader/efi_boottime.o
AR      fs/fat/built-in.a
CC      fs/fs_internal.o
CC      net/eth-uclass.o
AR      fs/built-in.a
CC      lib/efi_loader/efi_helper.o
CC      lib/lzma/LzmaTools.o
AR      lib/lzma/built-in.a
AR      lib/crypto/built-in.a
CC      lib/zlib/zlib.o
CC      net/eth_bootdev.o
CC      lib/efi_loader/efi_capsule.o
CC      net/eth_common.o
CC      lib/efi_loader/efi_firmware.o
CC      lib/efi_loader/efi_console.o
CC      net/net-common.o
AR      net/built-in.a
CC      lib/libfdt/fdt.o
CC      lib/efi_loader/efi_device_path.o
AR      lib/zlib/built-in.a
CC      lib/charset.o
CC      lib/efi_loader/efi_device_path_to_text.o
CC      lib/libfdt/fdt_ro.o
CC      lib/libfdt/fdt_wip.o
CC      lib/crc8.o
CC      lib/efi_loader/efi_device_path_utilities.o
CC      lib/smbios.o
CC      lib/libfdt/fdt_strerror.o
CC      lib/efi_loader/efi_dt_fixup.o
CC      lib/libfdt/fdt_sw.o
CC      lib/libfdt/fdt_rw.o
CC      lib/ldiv.o
CC      lib/efi_loader/efi_fdt.o
CC      lib/net_utils.o
CC      lib/rc4.o
CC      lib/efi_loader/efi_file.o
CC      lib/list_sort.o
CC      lib/libfdt/fdt_empty_tree.o
CC      lib/crc16.o
CC      lib/libfdt/fdt_addresses.o
CC      lib/crc16-ccitt.o
CC      lib/hash-checksum.o
CC      lib/libfdt/fdt_overlay.o
CC      lib/sha1.o
CC      lib/efi_loader/efi_hii.o
CC      lib/efi_loader/efi_hii_config.o
CC      lib/gunzip.o
AR      lib/libfdt/built-in.a
CC      lib/efi_loader/efi_image_loader.o
CC      lib/lz4_wrapper.o
CC      lib/fdtdec_common.o
CC      lib/fdtdec.o
CC      lib/efi_loader/efi_load_options.o
CC      lib/efi_loader/efi_memory.o
CC      lib/efi_loader/efi_root_node.o
CC      lib/qsort.o
CC      lib/efi_loader/efi_runtime.o
CC      lib/hashtable.o
CC      lib/efi_loader/efi_setup.o
CC      lib/efi_loader/efi_string.o
CC      lib/errno.o
CC      lib/display_options.o
CC      lib/efi_loader/efi_unicode_collation.o
CC      lib/crc32.o
CC      lib/efi_loader/efi_var_common.o
CC      lib/efi_loader/efi_var_mem.o
CC      lib/ctype.o
CC      lib/efi_loader/efi_variable.o
CC      lib/div64.o
CC      lib/efi_loader/efi_var_file.o
CC      lib/hang.o
CC      lib/efi_loader/efi_watchdog.o
CC      lib/linux_compat.o
CC      lib/efi_loader/efi_esrt.o
CC      lib/efi_loader/efi_disk.o
CC      lib/efi_loader/efi_gop.o
CC      lib/efi_loader/efi_net.o
CC      lib/efi_loader/efi_smbios.o
CC      lib/efi_loader/efi_load_initrd.o
CC      lib/efi_loader/efi_conformance.o
CC      lib/efi_loader/efi_debug_support.o
CC      lib/efi_loader/helloworld.o
AS      lib/efi_loader/efi_crt0.o
CC      lib/efi_loader/efi_reloc.o
CC      lib/linux_string.o
CC      lib/efi_loader/efi_freestanding.o
CC      lib/efi_loader/smbiosdump.o
CC      lib/lmb.o
CC      lib/membuf.o
CC      lib/efi_loader/initrddump.o
CC      lib/efi_loader/dtbdump.o
CC      lib/efi_loader/testapp.o
CC      lib/efi_loader/dbginfodump.o
CC      lib/slre.o
CC      lib/string.o
AR      lib/efi_loader/built-in.a
LD      lib/efi_loader/helloworld_efi.so
LD      lib/efi_loader/smbiosdump_efi.so
CC      lib/tables_csum.o
LD      lib/efi_loader/initrddump_efi.so
LD      lib/efi_loader/dtbdump_efi.so
CC      lib/time.o
LD      lib/efi_loader/testapp_efi.so
LD      lib/efi_loader/dbginfodump_efi.so
OBJCOPY lib/efi_loader/helloworld.efi
CC      lib/hexdump.o
OBJCOPY lib/efi_loader/smbiosdump.efi
OBJCOPY lib/efi_loader/initrddump.efi
OBJCOPY lib/efi_loader/dtbdump.efi
OBJCOPY lib/efi_loader/testapp.efi
OBJCOPY lib/efi_loader/dbginfodump.efi
CC      lib/uuid.o
CC      lib/rand.o
CC      lib/panic.o
CC      lib/vsprintf.o
CC      lib/strto.o
CC      lib/abuf.o
CC      lib/alist.o
CC      lib/date.o
CC      lib/rtc-lib.o
CC      lib/elf.o
AR      lib/built-in.a
AR      examples/built-in.a
LD      u-boot
OBJCOPY u-boot.srec
OBJCOPY u-boot-nodtb.bin
SYM     u-boot.sym
RELOC   u-boot-nodtb.bin
DTC     arch/arm/dts/bcm2835-rpi-a.dtb
DTC     arch/arm/dts/bcm2835-rpi-a-plus.dtb
DTC     arch/arm/dts/bcm2835-rpi-b.dtb
DTC     arch/arm/dts/bcm2835-rpi-b-plus.dtb
DTC     arch/arm/dts/bcm2835-rpi-b-rev2.dtb
DTC     arch/arm/dts/bcm2835-rpi-cm1-io1.dtb
DTC     arch/arm/dts/bcm2835-rpi-zero.dtb
DTC     arch/arm/dts/bcm2835-rpi-zero-w.dtb
DTC     arch/arm/dts/bcm2836-rpi-2-b.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-a-plus.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-b.dtb
DTC     arch/arm/dts/bcm2837-rpi-3-b-plus.dtb
DTC     arch/arm/dts/bcm2837-rpi-cm3-io3.dtb
DTC     arch/arm/dts/bcm2711-rpi-4-b.dtb
COPY    dts/dt.dtb
COPY    u-boot.bin
OFCHK   .config
```
---

## 10. Hardware Verification Summary

| **Check** | **Status** |
|---|---|
| SD card preparation | **Pass** |
| Firmware starts | **Pass** |
| U-Boot banner appears | **Pass** |
| `U-Boot>` prompt reached | **Pass** |
| Commands tested | `version`, `bdinfo`, `printenv`, `help` |
| Serial log | Captured in Section 8 |

---

## 11. Notes and Observations

* **64-bit vs 32-bit Architecture Layout:** In the U-Boot source tree, 64-bit ARM platforms reside under `arch/arm/` (`arch/arm/cpu/armv8` and `arch/arm/dts/`), while setting `ARCH=arm64` with `rpi_3_defconfig` targets the 64-bit execution state (`Build = 64-bit` confirmed in `bdinfo`).
* **Primary UART Routing:** Enabling `enable_uart=1` alongside `dtoverlay=disable-bt` in `config.txt` frees the hardware PL011 UART (`UART0`) from the Bluetooth controller, providing a reliable `115200 8N1` serial console unaffected by core VPU clock scaling.

---

## 12. Repository & Submission Structure

To clone this repository along with the pinned `u-boot` (`v2026.07`) and Raspberry Pi `firmware` submodules:

```bash
git clone --recurse-submodules -b hw02-uboot https://github.com/Embedded-Sandeep/yocto-introduction-course.git
```

* **`u-boot/`**: Git submodule pinned to upstream U-Boot release tag `v2026.07`.
* **`firmware/`**: Git submodule pinned to the official Raspberry Pi firmware repository (`master`).
* **`rpi3-uboot-work/`**: Collected boot artifacts (`u-boot.bin`, `bcm2837-rpi-3-b.dtb`, `bootcode.bin`, `start.elf`, `fixup.dat`, `disable-bt.dtbo`, and `config.txt`) copied to the SD card.
* **`build-info.txt` & `uboot-build.log`**: Captured toolchain metadata and clean compilation log.
---

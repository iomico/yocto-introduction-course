# Notes — Linux Kernel Homework (`hw03-kernel`)

## Source tree

- Kernel tree: Raspberry Pi downstream Linux, `https://github.com/raspberrypi/linux.git`.
- The working transcript records a shallow clone using `git clone --depth=1`.

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git clone --depth=1 https://github.com/raspberrypi/linux.git
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls
arch   COPYING  Documentation  include   ipc      kernel    MAINTAINERS  net        rust     security  usr
block  CREDITS  drivers        init      Kbuild   lib       Makefile     README     samples  sound     virt
certs  crypto   fs             io_uring  Kconfig  LICENSES  mm           README.md  scripts  tools
```

## Set Environment

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ echo $PATH
/home/sandeep/.local/bin:/home/sandeep/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin:/snap/bin
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ export PATH=/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/toolchain/aarch64--glibc--stable-2024.05-1/bin:$PATH
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ echo $PATH
/home/sandeep/Downloads/iomicoYoctoEmbeddedLinuxCourse/toolchain/aarch64--glibc--stable-2024.05-1/bin:/home/sandeep/.local/bin:/home/sandeep/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin:/snap/bin
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ export CROSS_COMPILE=aarch64-linux-
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ export ARCH=arm64
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ 
```

## Target and configuration

- The course task names Raspberry Pi 4; the available test board was Raspberry Pi 3 Model B Rev 1.2.
- Built as ARM64 using `ARCH=arm64` and `CROSS_COMPILE=aarch64-linux-`.

make bcm2711_defconfig is not valid for all Raspberry Pi models. Its validity depends on both the CPU architecture (64-bit vs. 32-bit) and the kernel version / tree.
All 64-bit Raspberry Pi models (ARCH=arm64): In the official Raspberry Pi kernel tree (raspberrypi/linux), arch/arm64/configs/bcm2711_defconfig builds a unified 64-bit kernel (kernel8.img) with a 4 KB page size that boots on all 64-bit-capable boards

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls -a
.      .clang-format  crypto         .get_maintainer.ignore  include   Kconfig   MAINTAINERS  README         scripts   virt
..     .clippy.toml   Documentation  .git                    init      kernel    Makefile     README.md      security
arch   .cocciconfig   drivers        .gitattributes          io_uring  lib       mm           rust           sound
block  COPYING        .editorconfig  .github                 ipc       LICENSES  net          .rustfmt.toml  tools
certs  CREDITS        fs             .gitignore              Kbuild    .mailmap  .pylintrc    samples        usr
```
- Configured with `make bcm2711_defconfig`, followed by `make menuconfig`.


```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ make bcm2711_defconfig
  HOSTCC  scripts/basic/fixdep
  HOSTCC  scripts/kconfig/conf.o
  HOSTCC  scripts/kconfig/confdata.o
  HOSTCC  scripts/kconfig/expr.o
  LEX     scripts/kconfig/lexer.lex.c
  YACC    scripts/kconfig/parser.tab.[ch]
  HOSTCC  scripts/kconfig/lexer.lex.o
  HOSTCC  scripts/kconfig/menu.o
  HOSTCC  scripts/kconfig/parser.tab.o
  HOSTCC  scripts/kconfig/preprocess.o
  HOSTCC  scripts/kconfig/symbol.o
  HOSTCC  scripts/kconfig/util.o
  HOSTLD  scripts/kconfig/conf
#
# configuration written to .config
#
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls -a
.      .clang-format  CREDITS        fs                      .gitignore  Kbuild    .mailmap     .pylintrc      samples   usr
..     .clippy.toml   crypto         .get_maintainer.ignore  include     Kconfig   MAINTAINERS  README         scripts   virt
arch   .cocciconfig   Documentation  .git                    init        kernel    Makefile     README.md      security
block  .config        drivers        .gitattributes          io_uring    lib       mm           rust           sound
certs  COPYING        .editorconfig  .github                 ipc         LICENSES  net          .rustfmt.toml  tools

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ make menuconfig
  HOSTCC  scripts/kconfig/mconf.o
  HOSTCC  scripts/kconfig/lxdialog/checklist.o
  HOSTCC  scripts/kconfig/lxdialog/inputbox.o
  HOSTCC  scripts/kconfig/lxdialog/menubox.o
  HOSTCC  scripts/kconfig/lxdialog/textbox.o
  HOSTCC  scripts/kconfig/lxdialog/util.o
  HOSTCC  scripts/kconfig/lxdialog/yesno.o
  HOSTCC  scripts/kconfig/mnconf-common.o
  HOSTLD  scripts/kconfig/mconf
*** End of the configuration.
*** Execute 'make' to start the build or try 'make help'.
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ wc -l .config 
9944 .config
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls
arch   COPYING  Documentation  include   ipc      kernel    MAINTAINERS  net        rust     security  usr
block  CREDITS  drivers        init      Kbuild   lib       Makefile     README     samples  sound     virt
certs  crypto   fs             io_uring  Kconfig  LICENSES  mm           README.md  scripts  tools
```

- Set `CONFIG_LOCALVERSION` to `-v8-SandeepMane`, retaining the `-v8` marker.
- Kernel release reported by the build and boot output: `6.18.68-v8-SandeepMane+`.

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ./scripts/config --set-str CONFIG_LOCALVERSION "-v8-SandeepMane"

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ make prepare
  SYNC    include/config/auto.conf.cmd
  HOSTCC  scripts/dtc/dtc.o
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
  HOSTCC  scripts/dtc/dtc-lexer.lex.o
  HOSTCC  scripts/dtc/dtc-parser.tab.o
  HOSTLD  scripts/dtc/dtc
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
  HOSTLD  scripts/dtc/fdtoverlay
  TOUCH   include/generated/gcc-plugins.h
  HOSTCC  scripts/genksyms/genksyms.o
  YACC    scripts/genksyms/parse.tab.[ch]
  HOSTCC  scripts/genksyms/parse.tab.o
  LEX     scripts/genksyms/lex.lex.c
  HOSTCC  scripts/genksyms/lex.lex.o
  HOSTLD  scripts/genksyms/genksyms
  HOSTCC  scripts/kallsyms
  HOSTCC  scripts/sorttable
  HOSTCC  scripts/asn1_compiler
  WRAP    arch/arm64/include/generated/uapi/asm/kvm_para.h
  WRAP    arch/arm64/include/generated/uapi/asm/errno.h
  WRAP    arch/arm64/include/generated/uapi/asm/ioctl.h
  WRAP    arch/arm64/include/generated/uapi/asm/ioctls.h
  WRAP    arch/arm64/include/generated/uapi/asm/ipcbuf.h
  WRAP    arch/arm64/include/generated/uapi/asm/msgbuf.h
  WRAP    arch/arm64/include/generated/uapi/asm/poll.h
  WRAP    arch/arm64/include/generated/uapi/asm/resource.h
  WRAP    arch/arm64/include/generated/uapi/asm/sembuf.h
  WRAP    arch/arm64/include/generated/uapi/asm/shmbuf.h
  WRAP    arch/arm64/include/generated/uapi/asm/siginfo.h
  WRAP    arch/arm64/include/generated/uapi/asm/socket.h
  WRAP    arch/arm64/include/generated/uapi/asm/sockios.h
  WRAP    arch/arm64/include/generated/uapi/asm/stat.h
  WRAP    arch/arm64/include/generated/uapi/asm/swab.h
  WRAP    arch/arm64/include/generated/uapi/asm/termbits.h
  WRAP    arch/arm64/include/generated/uapi/asm/termios.h
  WRAP    arch/arm64/include/generated/uapi/asm/types.h
  SYSHDR  arch/arm64/include/generated/uapi/asm/unistd_64.h
  WRAP    arch/arm64/include/generated/asm/early_ioremap.h
  WRAP    arch/arm64/include/generated/asm/fprobe.h
  WRAP    arch/arm64/include/generated/asm/mcs_spinlock.h
  WRAP    arch/arm64/include/generated/asm/mmzone.h
  WRAP    arch/arm64/include/generated/asm/qrwlock.h
  WRAP    arch/arm64/include/generated/asm/qspinlock.h
  WRAP    arch/arm64/include/generated/asm/parport.h
  WRAP    arch/arm64/include/generated/asm/user.h
  WRAP    arch/arm64/include/generated/asm/delay.h
  WRAP    arch/arm64/include/generated/asm/div64.h
  WRAP    arch/arm64/include/generated/asm/dma-mapping.h
  WRAP    arch/arm64/include/generated/asm/dma.h
  WRAP    arch/arm64/include/generated/asm/emergency-restart.h
  WRAP    arch/arm64/include/generated/asm/hw_irq.h
  WRAP    arch/arm64/include/generated/asm/irq_regs.h
  WRAP    arch/arm64/include/generated/asm/kdebug.h
  WRAP    arch/arm64/include/generated/asm/kmap_size.h
  WRAP    arch/arm64/include/generated/asm/local.h
  WRAP    arch/arm64/include/generated/asm/local64.h
  WRAP    arch/arm64/include/generated/asm/mmiowb.h
  WRAP    arch/arm64/include/generated/asm/msi.h
  WRAP    arch/arm64/include/generated/asm/serial.h
  WRAP    arch/arm64/include/generated/asm/softirq_stack.h
  WRAP    arch/arm64/include/generated/asm/switch_to.h
  WRAP    arch/arm64/include/generated/asm/trace_clock.h
  WRAP    arch/arm64/include/generated/asm/unwind_user.h
  WRAP    arch/arm64/include/generated/asm/vga.h
  WRAP    arch/arm64/include/generated/asm/video.h
  SYSTBL  arch/arm64/include/generated/asm/syscall_table_32.h
  SYSTBL  arch/arm64/include/generated/asm/syscall_table_64.h
  SYSHDR  arch/arm64/include/generated/asm/unistd_32.h
  SYSHDR  arch/arm64/include/generated/asm/unistd_compat_32.h
  UPD     include/config/kernel.release
  UPD     include/generated/uapi/linux/version.h
  UPD     include/generated/utsrelease.h
  UPD     include/generated/compile.h
  GEN     arch/arm64/include/generated/asm/cpucap-defs.h
  GEN     arch/arm64/include/generated/asm/sysreg-defs.h
  CC      scripts/mod/empty.o
  HOSTCC  scripts/mod/mk_elfconfig
  MKELF   scripts/mod/elfconfig.h
  HOSTCC  scripts/mod/modpost.o
  CC      scripts/mod/devicetable-offsets.s
  UPD     scripts/mod/devicetable-offsets.h
  HOSTCC  scripts/mod/file2alias.o
  HOSTCC  scripts/mod/sumversion.o
  HOSTCC  scripts/mod/symsearch.o
  HOSTLD  scripts/mod/modpost
  UPD     include/generated/timeconst.h
  CC      kernel/bounds.s
  UPD     include/generated/bounds.h
  CC      arch/arm64/kernel/asm-offsets.s
  UPD     include/generated/asm-offsets.h
  CC      kernel/sched/rq-offsets.s
  UPD     include/generated/rq-offsets.h
  CALL    scripts/checksyscalls.sh
  CHKSHA1 include/linux/atomic/atomic-arch-fallback.h
  CHKSHA1 include/linux/atomic/atomic-instrumented.h
  CHKSHA1 include/linux/atomic/atomic-long.h
  LDS     arch/arm64/kernel/vdso/vdso.lds
  CC      arch/arm64/kernel/vdso/vgettimeofday.o
  AS      arch/arm64/kernel/vdso/note.o
  AS      arch/arm64/kernel/vdso/sigreturn.o
  CC      arch/arm64/kernel/vdso/vgetrandom.o
  AS      arch/arm64/kernel/vdso/vgetrandom-chacha.o
  LD      arch/arm64/kernel/vdso/vdso.so.dbg
  VDSOSYM include/generated/vdso-offsets.h
  OBJCOPY arch/arm64/kernel/vdso/vdso.so
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ make -s kernelrelease
6.18.68-v8-SandeepMane+

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ wc -l .config defconfig
  9944 .config
  1810 defconfig
 11754 total
``` 
## Host Details

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ uname -r
6.8.0-149-generic
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ cat /proc/version
Linux version 6.8.0-149-generic (buildd@lcy02-amd64-103) (x86_64-linux-gnu-gcc-12 (Ubuntu 12.3.0-1ubuntu1~22.04.3) 12.3.0, GNU ld (GNU Binutils for Ubuntu) 2.38) #149~22.04.1-Ubuntu SMP PREEMPT_DYNAMIC Wed Oct 28 20:58:45 UTC 

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ cat /proc/cmdline
BOOT_IMAGE=/boot/vmlinuz-6.8.0-149-generic root=UUID=dc4bb2c6-c3d4-4a8d-b047-7d10ed082ac6 ro quiet splash

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ file /boot/vmlinuz*
/boot/vmlinuz:                   symbolic link to vmlinuz-6.8.0-149-generic
/boot/vmlinuz-6.8.0-138-generic: regular file, no read permission
/boot/vmlinuz-6.8.0-149-generic: regular file, no read permission
/boot/vmlinuz.old:               symbolic link to vmlinuz-6.8.0-138-generic
```

## Build and tests

- Ran `make prepare` and `make -j$(nproc)`.
```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ make -j$(nproc)
  LD [M]  net/vmw_vsock/vmw_vsock_virtio_transport_common.ko
  LD [M]  net/vmw_vsock/vsock_loopback.ko
  LD [M]  net/nsh/nsh.ko
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls
arch        CREDITS        fs        Kbuild    MAINTAINERS              modules.order   rust      System.map  vmlinux.a
block       crypto         include   Kconfig   Makefile                 Module.symvers  samples   tools       vmlinux.o
built-in.a  defconfig      init      kernel    mm                       net             scripts   usr         vmlinux.unstripped
certs       Documentation  io_uring  lib       modules.builtin          README          security  virt
COPYING     drivers        ipc       LICENSES  modules.builtin.modinfo  README.md       sound     vmlinux

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ cd arch/arm64/boot/
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux/arch/arm64/boot$ ls
dts  Image  Image.gz  install.sh  Makefile
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux/arch/arm64/boot$ file Image
Image: Linux kernel ARM64 boot executable Image, little-endian, 4K pages
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux/arch/arm64/boot$ file Image.gz 
Image.gz: gzip compressed data, max compression, from Unix, original size modulo 2^32 29182464
```

- Generated `arch/arm64/boot/Image` and `Image.gz`.
- `file Image` identified an ARM64 boot executable, little-endian, 4K pages.


## Qemu Run Log for RPI3 kernel image.
Ran the kernel under QEMU `virt`. The kernel initialized but stopped at root-filesystem mounting because no rootfs/initramfs was provided. This is an expected limitation of that QEMU command, not a compile failure.

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux/arch/arm64/boot$ qemu-system-aarch64 -M virt -cpu cortex-a72 -m 1G -nographic -kernel Image  -append "console=ttyAMA0 earlycon keep_bootcon"
[    0.000000] Booting Linux on physical CPU 0x0000000000 [0x410fd083]
[    0.000000] Linux version 6.18.68-v8-SandeepMane+ (sandeep@sandeep-VirtualBox) (aarch64-linux-gcc.br_real (Buildroot 2021.11-12449-g1bef613319) 13.3.0, GNU ld (GNU Binutils) 2.41) #1 SMP PREEMPT Sun Dec 20 01:13:53 IST 2026
[    0.000000] KASLR enabled
[    0.000000] Machine model: linux,dummy-virt
[    0.000000] earlycon: pl11 at MMIO 0x0000000009000000 (options '')
[    0.000000] printk: legacy bootconsole [pl11] enabled
[    0.000000] printk: debug: skip boot console de-registration.
[    0.000000] efi: UEFI not found.
[    0.000000] OF: reserved mem: Reserved memory: No reserved-memory node in the DT
[    0.000000] NUMA: Faking a node at [mem 0x0000000040000000-0x000000007fffffff]
[    0.000000] NODE_DATA(0) allocated [mem 0x7fdfa500-0x7fdfd27f]
[    0.000000] Zone ranges:
[    0.000000]   DMA      [mem 0x0000000040000000-0x000000007fffffff]
[    0.000000]   DMA32    empty
[    0.000000]   Normal   empty
[    0.000000] Movable zone start for each node
[    0.000000] Early memory node ranges
[    0.000000]   node   0: [mem 0x0000000040000000-0x000000007fffffff]
[    0.000000] Initmem setup node 0 [mem 0x0000000040000000-0x000000007fffffff]
[    0.000000] cma: Reserved 5 MiB at 0x000000007e400000
[    0.000000] psci: probing for conduit method from DT.
[    0.000000] psci: PSCIv0.2 detected in firmware.
[    0.000000] psci: Using standard PSCI v0.2 function IDs
[    0.000000] psci: Trusted OS migration not required
[    0.000000] percpu: Embedded 33 pages/cpu s96280 r8192 d30696 u135168
[    0.000000] Detected PIPT I-cache on CPU0
[    0.000000] CPU features: detected: Spectre-v2
[    0.000000] CPU features: detected: Spectre-v3a
[    0.000000] CPU features: detected: Spectre-v4
[    0.000000] CPU features: detected: Spectre-BHB
[    0.000000] CPU features: kernel page table isolation forced ON by KASLR
[    0.000000] CPU features: detected: Kernel page table isolation (KPTI)
[    0.000000] CPU features: detected: ARM erratum 1742098
[    0.000000] CPU features: detected: ARM errata 1165522, 1319367, or 1530923
[    0.000000] alternatives: applying boot alternatives
[    0.000000] Kernel command line: console=ttyAMA0 earlycon keep_bootcon
[    0.000000] printk: log buffer data + meta data: 131072 + 458752 = 589824 bytes
[    0.000000] Dentry cache hash table entries: 131072 (order: 8, 1048576 bytes, linear)
[    0.000000] Inode-cache hash table entries: 65536 (order: 7, 524288 bytes, linear)
[    0.000000] Fallback order for Node 0: 0 
[    0.000000] Built 1 zonelists, mobility grouping on.  Total pages: 262144
[    0.000000] Policy zone: DMA
[    0.000000] mem auto-init: stack:all(zero), heap alloc:off, heap free:off
[    0.000000] SLUB: HWalign=64, Order=0-3, MinObjects=0, CPUs=1, Nodes=1
[    0.000000] ftrace: allocating 47193 entries in 186 pages
[    0.000000] ftrace: allocated 186 pages with 5 groups
[    0.000000] rcu: Preemptible hierarchical RCU implementation.
[    0.000000] rcu: 	RCU event tracing is enabled.
[    0.000000] rcu: 	RCU restricting CPUs from NR_CPUS=4 to nr_cpu_ids=1.
[    0.000000] 	Trampoline variant of Tasks RCU enabled.
[    0.000000] 	Rude variant of Tasks RCU enabled.
[    0.000000] 	Tracing variant of Tasks RCU enabled.
[    0.000000] rcu: RCU calculated value of scheduler-enlistment delay is 25 jiffies.
[    0.000000] rcu: Adjusting geometry for rcu_fanout_leaf=16, nr_cpu_ids=1
[    0.000000] RCU Tasks: Setting shift to 0 and lim to 1 rcu_task_cb_adjust=1 rcu_task_cpu_ids=1.
[    0.000000] RCU Tasks Rude: Setting shift to 0 and lim to 1 rcu_task_cb_adjust=1 rcu_task_cpu_ids=1.
[    0.000000] RCU Tasks Trace: Setting shift to 0 and lim to 1 rcu_task_cb_adjust=1 rcu_task_cpu_ids=1.
[    0.000000] NR_IRQS: 64, nr_irqs: 64, preallocated irqs: 0
[    0.000000] Root IRQ handler: gic_handle_irq
[    0.000000] GICv2m: range[mem 0x08020000-0x08020fff], SPI[80:143]
[    0.000000] rcu: srcu_init: Setting srcu_struct sizes based on contention.
[    0.000000] clocksource: jiffies: mask: 0xffffffff max_cycles: 0xffffffff, max_idle_ns: 7645041785100000 ns
[    0.000000] arch_timer: cp15 timer running at 62.50MHz (virt).
[    0.000000] clocksource: arch_sys_counter: mask: 0x1ffffffffffffff max_cycles: 0x1cd42e208c, max_idle_ns: 881590405314 ns
[    0.000061] sched_clock: 57 bits at 63MHz, resolution 16ns, wraps every 4398046511096ns
[    0.007216] Console: colour dummy device 80x25
[    0.008674] Calibrating delay loop (skipped), value calculated using timer frequency.. 125.00 BogoMIPS (lpj=250000)
[    0.008903] pid_max: default: 32768 minimum: 301
[    0.010290] LSM: initializing lsm=capability
[    0.012223] VFS: Disk quotas dquot_6.6.0
[    0.012357] VFS: Dquot-cache hash table entries: 512 (order 0, 4096 bytes)
[    0.012753] Mount-cache hash table entries: 2048 (order: 2, 16384 bytes, linear)
[    0.012840] Mountpoint-cache hash table entries: 2048 (order: 2, 16384 bytes, linear)
[    0.053961] rcu: Hierarchical SRCU implementation.
[    0.054100] rcu: 	Max phase no-delay instances is 1000.
[    0.056960] EFI services will not be available.
[    0.057626] smp: Bringing up secondary CPUs ...
[    0.058354] smp: Brought up 1 node, 1 CPU
[    0.058419] SMP: Total of 1 processors activated.
[    0.058479] CPU: All CPU(s) started at EL1
[    0.058711] CPU features: detected: 32-bit EL0 Support
[    0.058766] CPU features: detected: 32-bit EL1 Support
[    0.058912] CPU features: detected: CRC32 instructions
[    0.059099] CPU features: detected: PMUv3
[    0.099228] alternatives: applying system-wide alternatives
[    0.120557] Memory: 985052K/1048576K available (15040K kernel code, 2450K rwdata, 5144K rodata, 5696K init, 513K bss, 50344K reserved, 8192K cma-reserved)
[    0.144212] devtmpfs: initialized
[    0.164280] Enabled cp15_barrier support
[    0.164458] Enabled setend support
[    0.166817] posixtimers hash table entries: 512 (order: 1, 8192 bytes, linear)
[    0.167126] futex hash table entries: 256 (16384 bytes on 1 NUMA nodes, total 16 KiB, linear).
[    0.168829] 2G module region forced by RANDOMIZE_MODULE_REGION_FULL
[    0.168945] 0 pages in range for non-PLT usage
[    0.168982] 517008 pages in range for PLT usage
[    0.171347] pinctrl core: initialized pinctrl subsystem
[    0.176594] DMI not present or invalid.
[    0.193767] NET: Registered PF_NETLINK/PF_ROUTE protocol family
[    0.201959] DMA: preallocated 128 KiB GFP_KERNEL pool for atomic allocations
[    0.202700] DMA: preallocated 128 KiB GFP_KERNEL|GFP_DMA pool for atomic allocations
[    0.203353] DMA: preallocated 128 KiB GFP_KERNEL|GFP_DMA32 pool for atomic allocations
[    0.203607] audit: initializing netlink subsys (disabled)
[    0.208888] audit: type=2000 audit(0.004:1): state=initialized audit_enabled=0 res=1
[    0.211598] thermal_sys: Registered thermal governor 'step_wise'
[    0.211835] cpuidle: using governor menu
[    0.212678] hw-breakpoint: found 6 breakpoint and 4 watchpoint registers.
[    0.213026] ASID allocator initialised with 32768 entries
[    0.213999] Serial: AMBA PL011 UART driver
[    0.241633] 9000000.pl011: ttyAMA0 at MMIO 0x9000000 (irq = 13, base_baud = 0) is a PL011 rev1
[    0.242945] printk: console [ttyAMA0] enabled
[    0.242945] printk: console [ttyAMA0] enabled
[    0.461015] iommu: Default domain type: Translated
[    0.461015] iommu: Default domain type: Translated
[    0.462383] iommu: DMA domain TLB invalidation policy: strict mode
[    0.462383] iommu: DMA domain TLB invalidation policy: strict mode
[    0.486910] SCSI subsystem initialized
[    0.486910] SCSI subsystem initialized
[    0.489345] usbcore: registered new interface driver usbfs
[    0.489345] usbcore: registered new interface driver usbfs
[    0.490072] usbcore: registered new interface driver hub
[    0.490072] usbcore: registered new interface driver hub
[    0.490557] usbcore: registered new device driver usb
[    0.490557] usbcore: registered new device driver usb
[    0.492738] pps_core: LinuxPPS API ver. 1 registered
[    0.492738] pps_core: LinuxPPS API ver. 1 registered
[    0.493035] pps_core: Software ver. 5.3.6 - Copyright 2005-2007 Rodolfo Giometti <giometti@linux.it>
[    0.493035] pps_core: Software ver. 5.3.6 - Copyright 2005-2007 Rodolfo Giometti <giometti@linux.it>
[    0.496531] PTP clock support registered
[    0.496531] PTP clock support registered
[    0.971001] vgaarb: loaded
[    0.971001] vgaarb: loaded
[    0.974874] clocksource: Switched to clocksource arch_sys_counter
[    0.974874] clocksource: Switched to clocksource arch_sys_counter
[    1.073486] NET: Registered PF_INET protocol family
[    1.073486] NET: Registered PF_INET protocol family
[    1.079892] IP idents hash table entries: 16384 (order: 5, 131072 bytes, linear)
[    1.079892] IP idents hash table entries: 16384 (order: 5, 131072 bytes, linear)
[    1.095698] tcp_listen_portaddr_hash hash table entries: 512 (order: 1, 8192 bytes, linear)
[    1.095698] tcp_listen_portaddr_hash hash table entries: 512 (order: 1, 8192 bytes, linear)
[    1.103678] Table-perturb hash table entries: 65536 (order: 6, 262144 bytes, linear)
[    1.103678] Table-perturb hash table entries: 65536 (order: 6, 262144 bytes, linear)
[    1.103908] TCP established hash table entries: 8192 (order: 4, 65536 bytes, linear)
[    1.103908] TCP established hash table entries: 8192 (order: 4, 65536 bytes, linear)
[    1.107153] TCP bind hash table entries: 8192 (order: 6, 262144 bytes, linear)
[    1.107153] TCP bind hash table entries: 8192 (order: 6, 262144 bytes, linear)
[    1.109655] TCP: Hash tables configured (established 8192 bind 8192)
[    1.109655] TCP: Hash tables configured (established 8192 bind 8192)
[    1.111206] MPTCP token hash table entries: 1024 (order: 3, 24576 bytes, linear)
[    1.111206] MPTCP token hash table entries: 1024 (order: 3, 24576 bytes, linear)
[    1.111912] UDP hash table entries: 512 (order: 3, 32768 bytes, linear)
[    1.111912] UDP hash table entries: 512 (order: 3, 32768 bytes, linear)
[    1.112226] UDP-Lite hash table entries: 512 (order: 3, 32768 bytes, linear)
[    1.112226] UDP-Lite hash table entries: 512 (order: 3, 32768 bytes, linear)
[    1.115672] NET: Registered PF_UNIX/PF_LOCAL protocol family
[    1.115672] NET: Registered PF_UNIX/PF_LOCAL protocol family
[    1.119449] RPC: Registered named UNIX socket transport module.
[    1.119449] RPC: Registered named UNIX socket transport module.
[    1.119811] RPC: Registered udp transport module.
[    1.119811] RPC: Registered udp transport module.
[    1.120022] RPC: Registered tcp transport module.
[    1.120022] RPC: Registered tcp transport module.
[    1.120288] RPC: Registered tcp-with-tls transport module.
[    1.120288] RPC: Registered tcp-with-tls transport module.
[    1.120535] RPC: Registered tcp NFSv4.1 backchannel transport module.
[    1.120535] RPC: Registered tcp NFSv4.1 backchannel transport module.
[    1.121531] PCI: CLS 0 bytes, default 64
[    1.121531] PCI: CLS 0 bytes, default 64
[    1.126381] kvm [1]: HYP mode not available
[    1.126381] kvm [1]: HYP mode not available
[    1.130060] Initialise system trusted keyrings
[    1.130060] Initialise system trusted keyrings
[    1.148103] workingset: timestamp_bits=42 max_order=18 bucket_order=0
[    1.148103] workingset: timestamp_bits=42 max_order=18 bucket_order=0
[    1.154250] NFS: Registering the id_resolver key type
[    1.154250] NFS: Registering the id_resolver key type
[    1.155097] Key type id_resolver registered
[    1.155097] Key type id_resolver registered
[    1.155359] Key type id_legacy registered
[    1.155359] Key type id_legacy registered
[    1.155902] nfs4filelayout_init: NFSv4 File Layout Driver Registering...
[    1.155902] nfs4filelayout_init: NFSv4 File Layout Driver Registering...
[    1.156426] nfs4flexfilelayout_init: NFSv4 Flexfile Layout Driver Registering...
[    1.156426] nfs4flexfilelayout_init: NFSv4 Flexfile Layout Driver Registering...
[    1.163104] Key type asymmetric registered
[    1.163104] Key type asymmetric registered
[    1.168127] Asymmetric key parser 'x509' registered
[    1.168127] Asymmetric key parser 'x509' registered
[    1.168693] Block layer SCSI generic (bsg) driver version 0.4 loaded (major 246)
[    1.168693] Block layer SCSI generic (bsg) driver version 0.4 loaded (major 246)
[    1.176061] io scheduler mq-deadline registered
[    1.176061] io scheduler mq-deadline registered
[    1.181296] io scheduler kyber registered
[    1.181296] io scheduler kyber registered
[    1.181824] io scheduler bfq registered
[    1.181824] io scheduler bfq registered
[    1.187070] ledtrig-cpu: registered to indicate activity on CPUs
[    1.187070] ledtrig-cpu: registered to indicate activity on CPUs
[    1.228063] vc-mem: phys_addr:0x00000000 mem_base=0x00000000 mem_size:0x00000000(0 MiB)
[    1.228063] vc-mem: phys_addr:0x00000000 mem_base=0x00000000 mem_size:0x00000000(0 MiB)
[    1.267896] brd: module loaded
[    1.267896] brd: module loaded
[    1.302527] loop: module loaded
[    1.302527] loop: module loaded
[    1.304980] Loading iSCSI transport class v2.0-870.
[    1.304980] Loading iSCSI transport class v2.0-870.
[    1.337102] usbcore: registered new interface driver lan78xx
[    1.337102] usbcore: registered new interface driver lan78xx
[    1.337791] usbcore: registered new interface driver smsc95xx
[    1.337791] usbcore: registered new interface driver smsc95xx
[    1.338765] dwc_otg: version 3.00a 10-AUG-2012 (platform bus)
[    1.338765] dwc_otg: version 3.00a 10-AUG-2012 (platform bus)
[    1.342218] usbcore: registered new interface driver uas
[    1.342218] usbcore: registered new interface driver uas
[    1.343876] usbcore: registered new interface driver usb-storage
[    1.343876] usbcore: registered new interface driver usb-storage
[    1.360157] mousedev: PS/2 mouse device common for all mice
[    1.360157] mousedev: PS/2 mouse device common for all mice
[    1.364334] sdhci: Secure Digital Host Controller Interface driver
[    1.364334] sdhci: Secure Digital Host Controller Interface driver
[    1.364780] sdhci: Copyright(c) Pierre Ossman
[    1.364780] sdhci: Copyright(c) Pierre Ossman
[    1.365344] sdhci-pltfm: SDHCI platform and OF driver helper
[    1.365344] sdhci-pltfm: SDHCI platform and OF driver helper
[    1.366442] hid: raw HID events driver (C) Jiri Kosina
[    1.366442] hid: raw HID events driver (C) Jiri Kosina
[    1.367305] usbcore: registered new interface driver usbhid
[    1.367305] usbcore: registered new interface driver usbhid
[    1.367693] usbhid: USB HID core driver
[    1.367693] usbhid: USB HID core driver
[    1.385890] hw perfevents: enabled with armv8_pmuv3 PMU driver, 5 (0,8000000f) counters available
[    1.385890] hw perfevents: enabled with armv8_pmuv3 PMU driver, 5 (0,8000000f) counters available
[    1.388782] NET: Registered PF_PACKET protocol family
[    1.388782] NET: Registered PF_PACKET protocol family
[    1.390641] Key type dns_resolver registered
[    1.390641] Key type dns_resolver registered
[    1.497429] registered taskstats version 1
[    1.497429] registered taskstats version 1
[    1.499141] Loading compiled-in X.509 certificates
[    1.499141] Loading compiled-in X.509 certificates
[    1.519186] Demotion targets for Node 0: null
[    1.519186] Demotion targets for Node 0: null
[    1.520721] Key type .fscrypt registered
[    1.520721] Key type .fscrypt registered
[    1.521100] Key type fscrypt-provisioning registered
[    1.521100] Key type fscrypt-provisioning registered
[    1.538228] of_cfs_init
[    1.538228] of_cfs_init
[    1.540453] of_cfs_init: OK
[    1.540453] of_cfs_init: OK
[    1.594617] clk: Disabling unused clocks
[    1.594617] clk: Disabling unused clocks
[    1.601243] PM: genpd: Disabling unused power domains
[    1.601243] PM: genpd: Disabling unused power domains
[    1.628095] check access for rdinit=/init failed: -2, ignoring
[    1.628095] check access for rdinit=/init failed: -2, ignoring
[    1.635959] /dev/root: Can't lookup blockdev
[    1.635959] /dev/root: Can't lookup blockdev
[    1.636982] VFS: Cannot open root device "" or unknown-block(0,0): error -19
[    1.636982] VFS: Cannot open root device "" or unknown-block(0,0): error -19
[    1.649978] Please append a correct "root=" boot option; here are the available partitions:
[    1.649978] Please append a correct "root=" boot option; here are the available partitions:
[    1.650420] 0100            4096 ram0 
[    1.650420] 0100            4096 ram0 
[    1.650546]  (driver?)
[    1.650546]  (driver?)
[    1.650719] 0101            4096 ram1 
[    1.650719] 0101            4096 ram1 
[    1.650733]  (driver?)
[    1.650733]  (driver?)
[    1.650853] 0102            4096 ram2 
[    1.650853] 0102            4096 ram2 
[    1.650861]  (driver?)
[    1.650861]  (driver?)
[    1.650971] 0103            4096 ram3 
[    1.650971] 0103            4096 ram3 
[    1.650978]  (driver?)
[    1.650978]  (driver?)
[    1.651091] 0104            4096 ram4 
[    1.651091] 0104            4096 ram4 
[    1.655222]  (driver?)
[    1.655222]  (driver?)
[    1.667670] 0105            4096 ram5 
[    1.667670] 0105            4096 ram5 
[    1.667701]  (driver?)
[    1.667701]  (driver?)
[    1.667988] 0106            4096 ram6 
[    1.667988] 0106            4096 ram6 
[    1.667996]  (driver?)
[    1.667996]  (driver?)
[    1.668273] 0107            4096 ram7 
[    1.668273] 0107            4096 ram7 
[    1.668280]  (driver?)
[    1.668280]  (driver?)
[    1.669112] 0108            4096 ram8 
[    1.669112] 0108            4096 ram8 
[    1.669135]  (driver?)
[    1.669135]  (driver?)
[    1.670086] 0109            4096 ram9 
[    1.670086] 0109            4096 ram9 
[    1.670105]  (driver?)
[    1.670105]  (driver?)
[    1.670530] 010a            4096 ram10 
[    1.670530] 010a            4096 ram10 
[    1.670543]  (driver?)
[    1.670543]  (driver?)
[    1.670662] 010b            4096 ram11 
[    1.670662] 010b            4096 ram11 
[    1.670670]  (driver?)
[    1.670670]  (driver?)
[    1.670785] 010c            4096 ram12 
[    1.670785] 010c            4096 ram12 
[    1.670792]  (driver?)
[    1.670792]  (driver?)
[    1.670908] 010d            4096 ram13 
[    1.670908] 010d            4096 ram13 
[    1.670915]  (driver?)
[    1.670915]  (driver?)
[    1.671025] 010e            4096 ram14 
[    1.671025] 010e            4096 ram14 
[    1.671031]  (driver?)
[    1.671031]  (driver?)
[    1.671135] 010f            4096 ram15 
[    1.671135] 010f            4096 ram15 
[    1.671141]  (driver?)
[    1.671141]  (driver?)
[    1.671434] List of all bdev filesystems:
[    1.671434] List of all bdev filesystems:
[    1.671518]  ext3
[    1.671518]  ext3
[    1.671546]  ext2
[    1.671546]  ext2
[    1.671609]  ext4
[    1.671609]  ext4
[    1.671652]  vfat
[    1.671652]  vfat
[    1.671690]  msdos
[    1.671690]  msdos
[    1.671727]  f2fs
[    1.671727]  f2fs
[    1.671769] 
[    1.671769] 
[    1.672011] Kernel panic - not syncing: VFS: Unable to mount root fs on unknown-block(0,0)
[    1.672011] Kernel panic - not syncing: VFS: Unable to mount root fs on unknown-block(0,0)
[    1.672459] CPU: 0 UID: 0 PID: 1 Comm: swapper/0 Not tainted 6.18.68-v8-SandeepMane+ #1 PREEMPT 
[    1.672459] CPU: 0 UID: 0 PID: 1 Comm: swapper/0 Not tainted 6.18.68-v8-SandeepMane+ #1 PREEMPT 
[    1.672783] Hardware name: linux,dummy-virt (DT)
[    1.672783] Hardware name: linux,dummy-virt (DT)
[    1.673127] Call trace:
[    1.673127] Call trace:
[    1.673330]  show_stack+0x20/0x38 (C)
[    1.673330]  show_stack+0x20/0x38 (C)
[    1.674026]  dump_stack_lvl+0x34/0x90
[    1.674026]  dump_stack_lvl+0x34/0x90
[    1.674171]  dump_stack+0x18/0x28
[    1.674171]  dump_stack+0x18/0x28
[    1.674291]  vpanic+0x2e4/0x330
[    1.674291]  vpanic+0x2e4/0x330
[    1.674399]  panic+0x68/0x70
[    1.674399]  panic+0x68/0x70
[    1.674511]  mount_root_generic+0x290/0x378
[    1.674511]  mount_root_generic+0x290/0x378
[    1.675681]  mount_root+0x17c/0x348
[    1.675681]  mount_root+0x17c/0x348
[    1.675800]  prepare_namespace+0x74/0x2b8
[    1.675800]  prepare_namespace+0x74/0x2b8
[    1.675898]  kernel_init_freeable+0x378/0x3c0
[    1.675898]  kernel_init_freeable+0x378/0x3c0
[    1.675994]  kernel_init+0x28/0x1f8
[    1.675994]  kernel_init+0x28/0x1f8
[    1.676078]  ret_from_fork+0x10/0x20
[    1.676078]  ret_from_fork+0x10/0x20
[    1.676690] Kernel Offset: 0x1d72800000 from 0xffffffc080000000
[    1.676690] Kernel Offset: 0x1d72800000 from 0xffffffc080000000
[    1.676918] PHYS_OFFSET: 0x40000000
[    1.676918] PHYS_OFFSET: 0x40000000
[    1.677049] CPU features: 0x080000,04027800,40004000,0400421b
[    1.677049] CPU features: 0x080000,04027800,40004000,0400421b
[    1.677222] Memory Limit: none
[    1.677222] Memory Limit: none
[    1.677700] ---[ end Kernel panic - not syncing: VFS: Unable to mount root fs on unknown-block(0,0) ]---
[    1.677700] ---[ end Kernel panic - not syncing: VFS: Unable to mount root fs on unknown-block(0,0) ]---
```

## QEMU log details

Kernel execution verified

Log confirms:

| Check                 | Result                            |
| --------------------- | --------------------------------- |
| ARM64 kernel loaded   | Pass                              |
| Kernel version        | `6.18.68-v8-SandeepMane+`         |
| Boot compiler         | Bootlin GCC 13.3.0                |
| Serial console        | `ttyAMA0` working                 |
| Kernel initialization | Progressed through initialization |
| Root filesystem       | Not available                     |
| Final result          | Kernel panic at root mount        |

The panic is expected with your current QEMU command because you did not provide a root filesystem or initramfs:

```
VFS: Cannot open root device "" or unknown-block(0,0)
Kernel panic - not syncing: VFS: Unable to mount root fs
```

This does not mean your kernel compilation failed.

- Reused the existing U-Boot SD card and copied the kernel image. The kernel's Pi 3 DTB was identified at `arch/arm64/boot/dts/broadcom/bcm2837-rpi-3-b.dtb`.
- U-Boot initially failed to access `mmc 0:1` because the FAT filesystem was on the whole SD device and there was no partition table. The successful manual boot used the whole-device FAT selector `mmc 0:0`.
- Booted the kernel on the physical Raspberry Pi 3 Model B Rev 1.2. Serial output confirmed the board model, kernel version, early UART console and four CPUs.

```bash
U-Boot> mmc dev 0
switch to partitions #0, OK
mmc0 is current device
U-Boot> mmc rescan
U-Boot> mmc info
Device: mmc@7e202000
Manufacturer ID: 3
OEM: 5344
Name: SL16G
Bus Speed: 50000000
Mode: SD High Speed (50MHz)
Rd Block Len: 512
SD version 3.0
High Capacity: Yes
Capacity: 14.8 GiB
Bus Width: 4-bit
Erase Group Size: 512 Bytes
U-Boot> part list mmc 0
## Unknown partition table type 0
U-Boot> fatls mmc 0:0
    52624   bootcode.bin
  2959552   start.elf
     7234   fixup.dat
    24104   bcm2837-rpi-3-b.dtb
   661200   u-boot.bin
       66   config.txt
            overlays/
 29182464   Image
7 file(s), 1 dir(s)
U-Boot> fatload mmc 0:0 ${kernel_addr_r} Image
29182464 bytes read in 1211 ms (23 MiB/s)
U-Boot> fatload mmc 0:0 ${fdt_addr_r} bcm2837-rpi-3-b.dtb
24104 bytes read in 5 ms (4.6 MiB/s)
U-Boot> fdt addr ${fdt_addr_r}
Working FDT set to 5600000
U-Boot> setenv bootargs 'console=ttyAMA0,115200 earlycon'
U-Boot> printenv bootargs                                
bootargs=console=ttyAMA0,115200 earlycon
U-Boot>
U-Boot> booti ${kernel_addr_r} - ${fdt_addr_r}
Moving Image from 0x80000 to 0x200000, end=0x1e70000
## Flattened Device Tree blob at 05600000
   Booting using the fdt blob at 0x5600000
Working FDT set to 5600000
   Loading Device Tree to 000000001fff7000, end 000000001ffffe27 ... OK
Working FDT set to 1fff7000
Starting kernel ...
[    0.000000] Booting Linux on physical CPU 0x0000000000 [0x410fd034]
[    0.000000] Linux version 6.18.68-v8-SandeepMane+ (sandeep@sandeep-VirtualBox) (aarch64-linux-gcc.br_real (Buildroot 2021.11-12449-g1bef66
[    0.000000] KASLR enabled
[    0.000000] Machine model: Raspberry Pi 3 Model B Rev 1.2
[    0.000000] earlycon: bcm2835aux0 at MMIO32 0x000000003f215040 (options '115200n8')
[    0.000000] printk: legacy bootconsole [bcm2835aux0] enabled
[    0.000000] efi: UEFI not found.
[    0.000000] Reserved memory: created CMA memory pool at 0x0000000037400000, size 64 MiB
[    0.000000] OF: reserved mem: initialized node linux,cma, compatible id shared-dma-pool
[    0.000000] OF: reserved mem: 0x0000000037400000..0x000000003b3fffff (65536 KiB) map reusable linux,cma
[    0.000000] NUMA: Faking a node at [mem 0x0000000000000000-0x000000003b3fffff]
[    0.000000] NODE_DATA(0) allocated [mem 0x3720f4c0-0x3721223f]
[    0.000000] Zone ranges:
[    0.000000]   DMA      [mem 0x0000000000000000-0x000000003b3fffff]
[    0.000000]   DMA32    empty
[    0.000000]   Normal   empty
[    0.000000] Movable zone start for each node
[    0.000000] Early memory node ranges
[    0.000000]   node   0: [mem 0x0000000000000000-0x000000003b3fffff]
[    0.000000] Initmem setup node 0 [mem 0x0000000000000000-0x000000003b3fffff]
[    0.000000] On node 0, zone DMA: 19456 pages in unavailable ranges
[    0.000000] percpu: Embedded 33 pages/cpu s96280 r8192 d30696 u135168
[    0.000000] Detected VIPT I-cache on CPU0
[    0.000000] CPU features: kernel page table isolation forced ON by KASLR
[    0.000000] CPU features: detected: Kernel page table isolation (KPTI)
[    0.000000] CPU features: detected: ARM erratum 843419
[    0.000000] CPU features: detected: ARM erratum 845719
[    0.000000] alternatives: applying boot alternatives
[    0.000000] rcu: Preemptible hierarchical RCU implementation.
[    0.000000] rcu:     RCU event tracing is enabled.
[    0.000000]  Trampoline variant of Tasks RCU enabled.
[    0.000000]  Rude variant of Tasks RCU enabled.
[    0.000000]  Tracing variant of Tasks RCU enabled.
[    0.000000] rcu: RCU calculated value of scheduler-enlistment delay is 25 jiffies.
[    0.000000] NR_IRQS: 64, nr_irqs: 64, preallocated irqs: 0
[    0.000000] Root IRQ handler: bcm2836_arm_irqchip_handle_irq
[    0.000000] arch_timer: cp15 timer running at 19.20MHz (phys).
[    0.000000] smp: Bringing up secondary CPUs ...
[    0.094520] Detected VIPT I-cache on CPU1
[    0.094657] CPU1: Booted secondary processor 0x0000000001 [0x410fd034]
[    0.096026] Detected VIPT I-cache on CPU2
[    0.096137] CPU2: Booted secondary processor 0x0000000002 [0x410fd034]
[    0.097386] Detected VIPT I-cache on CPU3
[    0.097494] CPU3: Booted secondary processor 0x0000000003 [0x410fd034]
[    0.097878] smp: Brought up 1 node, 4 CPUs
[    0.134086] SMP: Total of 4 processors activated.
[    0.138866] CPU: All CPU(s) started at EL2
[    0.170519] Memory: 850068K/970752K available (15040K kernel code, 2450K rwdata, 5144K rodata, 5696K init, 513K bss, 49660K reserved, 65536K c
[    0.185436] devtmpfs: initialized
[    0.200391] Enabled cp15_barrier support
[    0.204412] Enabled setend support
[    0.208572] posixtimers hash table entries: 2048 (order: 3, 32768 bytes)
[    0.216168] futex hash table entries: 1024 (65536 bytes in total)
[    0.226389] 2G module region forced by RANDOMIZE_MODULE_REGION_FULL
[    0.232832] 0 pages in range for non-PLT usage
[    0.232843] 517008 pages in range for PLT usage
```

## Hardware boot validation

Kernel boot successful

| Validation            | Evidence from your log            |
| --------------------- | --------------------------------- |
| Kernel execution      | Linux 6.18.68 started             |
| Architecture          | ARM64 / AArch64                   |
| Board detection       | Raspberry Pi 3 Model B Rev 1.2    |
| Device Tree           | Correct Pi 3 hardware identified  |
| UART console          | `bcm2835aux0` initialized         |
| CPU initialization    | All 4 CPUs started                |
| Memory initialization | Approximately 970 MB detected     |
| SMP                   | 4 processors activated            |
| Kernel command line   | `console=ttyAMA0,115200 earlycon` |

Especially important:

```
Machine model: Raspberry Pi 3 Model B Rev 1.2
```

```
smp: Brought up 1 node, 4 CPUs
```

```
Memory: 850068K/970752K available
```

This confirms that your kernel and Device Tree are working together on the actual Raspberry Pi hardware.

## Achieved

Boot flow is now:

**Raspberry Pi 3 Boot ROM / Firmware**

**U-Boot v2026.07**

**Linux ARM64 Image (6.18.68)**

Verified

**Kernel initialization on Raspberry Pi 3**

CPU, memory, interrupt controller, timer and serial console

## Next

Since this lab does not require a root filesystem, we do not need to add one.

The kernel may eventually report a root filesystem mounting error and panic. That is expected when no root filesystem or initramfs is supplied. It does not invalidate the successful hardware kernel boot.


## Kernel Image Information:


```
sandeep@sandeep-VirtualBox:$ cd ~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ sha256sum arch/arm64/boot/Image

4e7e98fb24d7a8176ba76128a8747923f37025c83cdbfd087499a853f66a4cbd  arch/arm64/boot/Image

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ file arch/arm64/boot/Image

arch/arm64/boot/Image: Linux kernel ARM64 boot executable Image, little-endian, 4K pages

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course/linux$ ls -lh arch/arm64/boot/Image

-rw-rw-r-- 1 sandeep sandeep 28M Dec 20 01:14 arch/arm64/boot/Image
```





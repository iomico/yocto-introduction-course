# rpi3-hardware-boot 

```bash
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

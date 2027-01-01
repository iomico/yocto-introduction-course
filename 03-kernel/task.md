# Homework — The Linux Kernel

> **Lesson:** The Linux Kernel (L4) · **Board:** Raspberry Pi 4
> **Effort:** ~1 h of hands-on work + **15 min to 2 h of build time** (~120 min of CPU time, so it
> depends entirely on your core count). Start the build early and come back to it.

---

## The goal

> ## Build your own Linux kernel for the Raspberry Pi 4, boot it on the board, and prove the running kernel is the one *you* compiled.

That's it. **This document does not tell you the exact commands** — it tells you what has to be
true at the end, and points you at the places where the answers live. Finding your way there *is*
the exercise; the step-by-step walkthrough is published after the deadline.

**Kernel branch:** `rpi-6.18.y` *(the same for everyone — the marker you add in checkpoint 3 is what
tells your kernel apart.)*

---

## Before you start

You will need:

- The **bootable SD card with your own U-Boot** from the bootloader homework. This exercise builds
  directly on it — you are replacing what U-Boot loads.
- A **serial console** on the RPi4 (USB-TTL adapter on the header pins). We covered this in the
  lesson: without it you cannot see the kernel boot, and you will be debugging blind.
- A prepared Linux host — cross-toolchain and kernel build dependencies.
  👉 **[`system-setup.md`](../system-setup.md)** *(do this first. The **course Docker image** described
  there already has everything; missing host packages are the single most common source of confusing
  failures)*. Kernel-specific notes: [mini-guide](./guide-host-setup.md).

---

## What to hand in

Put your files in `03-kernel/` on your fork and tag the commit `hw03-kernel`.

| # | Deliverable | Why we ask |
|---|---|---|
| 1 | Your **serial boot log** — from the first line to the kernel panic it ends in | This is the evidence it really booted |
| 2 | The **`Linux version`** line from that log | Shows the kernel version *and* your personal marker (see checkpoint 3), which **compiler** built it and **when** |
| 3 | The **`Kernel command line:`** line from that log | Shows the command line that actually took effect |
| 4 | **`sha256sum`** of your `Image` (attach the `Image` too if the platform allows) | Identifies your build |
| 5 | A short **`notes.md`**: which tree + commit you used, what you changed, what broke and how you fixed it | The most interesting part to us — see "How this is assessed" |

**Yes, it ends in a panic, and that is a pass.** You haven't built a root filesystem yet — that is a
later lesson — so there is no shell to type commands into. The kernel boots, finds nothing to mount
and stops with `Kernel panic - not syncing: VFS: Unable to mount root fs`. Both lines above are
printed long before that.

Did you get a root filesystem from somewhere and boot to a shell? Then you can add the output of `uname -a`.
It is not required.

---

## The task, as checkpoints

Work through these in order. Each one is a *question to answer*, not a command to copy.

### 1. Get the right source

- Which kernel tree does a Raspberry Pi 4 need — **mainline** or the **vendor/downstream** tree? Why?
  *(Lesson slide: "Which kernel? Mainline vs vendor".)*
- Check out the **kernel branch** named above.
- 💡 The Raspberry Pi documentation has a page on building the kernel. Find it. It is the single most
  useful page for this homework.

### 2. Configure it for *this* board

- There is a ready-made baseline config for the Pi 4 in `arch/arm64/configs/`. Which file is it, and
  what does `make <that>` actually produce?
- Open the configuration menu and **look around** — do not change things at random.
- ❓ How would you *verify* your configuration actually applied, before spending an hour compiling?

### 3. Make it identifiably **yours** 🔑

- There is a config symbol whose whole job is to **append a string to the kernel version**. Find it
  in the menu — remember `/` searches by symbol name and shows you help, dependencies and location.
- ⚠️ **It already has a value.** Look at what the defconfig put there before you touch it, and note
  that the symbol is a plain string — setting it *replaces* what's there rather than adding to it.
  Keep what was there and extend it, e.g. `…-yourname`.
- ✅ Done right, the `Linux version` line in your boot log shows your string. **This is how we tell
  your kernel apart from everyone else's — the homework is not complete without it.**

### 4. Cross-compile

- Your laptop is x86; the Pi is arm64. Which **two variables** must `make` know about, and what are
  their values? *(Lesson slide: "Compiling: cross-compiling for the RPi4".)*
- One build produces **three** kinds of deliverable. What are they, and where does each land in the
  tree?
- ❓ How do you confirm the file you produced is an arm64 kernel and not an x86 one — *without*
  booting it? (Hint: one command, and it is in the lesson.)

### 5. Deploy to the card

- Your card has **one** partition, the FAT32 one from the bootloader homework. Which of your three
  kinds of deliverable go on it, and **why** does it have to be FAT?
- The modules don't go on the card yet. They belong in the root filesystem, which you build in a later
  lesson. There is a make target that installs them, and it takes a variable telling it *where*. Find
  both, install into an empty folder on your laptop, and keep that folder.
- ⚠️ Modules and kernel must come from the **same build** — mismatched modules refuse to load.

### 6. Boot it and capture the evidence

- Interrupt U-Boot and load your kernel and your device tree. The `.dtb` you load is the plain file:
  `dtoverlay=disable-bt` in `config.txt` only patched the firmware's own copy. Apply that overlay
  again in U-Boot *(its `fdt` command)*, or nothing will come after `Starting kernel ...`.
- Set the kernel command line so the kernel knows **where the console is** and **where the root
  filesystem will be**, and boot. Put `earlycon` on it too: that is what sends the log to the UART your
  device tree calls `serial0`.
- Capture the whole serial log, down to the panic.
- In that log, find the two lines listed in **What to hand in**. You don't need a shell for this.

---

## Stretch goal (optional, recommended)

**Make the boot measurably slower, then explain why.**

Change the **baud rate** of the console in your kernel command line to `9600` (remember to change
your terminal program to match, or you will just see garbage). Reboot and time it against `115200`.

- How much slower was it? Why should the *console* speed affect *boot* time at all?
- What would you do about it on a production device that must keep its logs?
- 💡 For this exercise the console has to be `ttyAMA0`, the PL011 serial port itself: `console=ttyAMA0,9600`,
  and no `earlycon`. `earlycon` always prints at the speed U-Boot left behind, so with it you would see no
  difference.

---

## How you'll know it worked

- The `Linux version` line in your boot log shows **your** marker string from checkpoint 3, **your**
  build date and the cross-compiler you used.
- The `Kernel command line:` line shows the command line you set.
- The log goes all the way to the root-filesystem panic.

---

## Common pitfalls

| Symptom | Likely cause |
|---|---|
| Weird, unrelated compile errors early on | **Missing host packages.** The build often fails somewhere random instead of saying what's absent → see [`system-setup.md`](../system-setup.md) §6 |
| Build succeeds but the result won't boot | You built for the **wrong architecture** — the two `make` variables were not set (check with `file`) |
| Nothing at all on the serial console | Baud mismatch, TX/RX not crossed, or the Pi's Bluetooth is holding the good UART — all covered in the lesson |
| U-Boot works, but nothing comes after `Starting kernel ...` | The `disable-bt` overlay isn't in the `.dtb` you loaded, or `earlycon` is missing from the kernel command line — see checkpoint 6 |
| U-Boot says `Bad device specification mmc 0` | The `.dtb` on your card is the one from the U-Boot build. It makes the SD card `mmc 1`. Copy the `.dtb` from your kernel build over it, as in checkpoint 5, and reboot |
| Boots, then `Kernel panic - not syncing: VFS: Unable to mount root fs` (or `No working init found`) | **Nothing is wrong.** You have no root filesystem yet, so this is where the homework ends |
| No `Linux version` line in the log | `quiet` is on your kernel command line, or you started capturing too late |
| No `modules.dep` in the folder you installed the modules into | `depmod` never ran — the host is missing `kmod`, and `modules_install` **exited 0 anyway**. See [`system-setup.md`](../system-setup.md) |
| `Linux version` has no personal marker | Checkpoint 3 was skipped, or the config was regenerated afterwards and overwrote it |
| `Linux version` lost its `-v8` | `CONFIG_LOCALVERSION` **replaces**, it doesn't append — you overwrote the `-v8` the defconfig set |

---

## No Raspberry Pi 4 on hand?

You can still do most of this, and you do **not** need a second kernel — the `bcm2711_defconfig`
kernel you build in checkpoint 4 boots fine under `qemu-system-aarch64` on the **`virt`** machine.
Stay on the one tree; the modules lesson will need it.

**`-kernel` on its own is enough.** With no root filesystem the kernel panics just as it does on the
board, and the lines you hand in are already in the log by then. Leave `root=` and `rootwait` out: `virt` has
no SD card, and with `rootwait` the kernel waits for one forever instead of panicking.

**Use `console=ttyAMA0`.** `virt` is not a Pi: the `serial0` you'd use on the board doesn't exist
there, and with it the log stays empty.

You don't need `-M raspi4b` here. QEMU emulates only a part of the Pi, so your kernel boots there only with a
changed device tree, and Linux doesn't hear what you type. `virt` reaches the same place with one short command.
The wrap-up homework comes back to `raspi4b`.

⚠️ **The stretch goal is hardware-only.** QEMU doesn't emulate UART baud timing, so 9600 and 115200
boot in exactly the same time. Reason it out on paper instead and say so.

You still practise *configure → cross-compile → boot → prove it's yours*, and checkpoints 1–4 and 6
all apply. Say so in your `notes.md` — you are not penalised for it. What you will miss is the
Pi-specific DTB and deployment path (checkpoint 5).

---

## How this is assessed

We are **not** grading you on whether the compile succeeded on the first try. We are looking at:

- Did the kernel boot, and is it demonstrably **yours**?
- **Your `notes.md`** — what you tried, what broke, how you worked it out. A build that fought you
  and that you understood is worth more than a clean one you copied.

If you follow the lesson and the pointers here, this is doable. **If you get properly stuck, bring
the question to the next session** — we open with exactly these, and the full walkthrough is
published afterwards so you can compare it against what you did.

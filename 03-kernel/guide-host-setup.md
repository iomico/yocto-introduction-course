# Mini-guide — Host setup for cross-compiling the kernel

> ## 👉 This has moved. Use the course-wide setup document: [`system-setup.md`](../system-setup.md)
>
> That file is the **single source of truth** for the build environment, and the **course Docker
> image** it describes already contains everything this homework needs. Do that first — it is the
> difference between an afternoon of kernel building and an afternoon of debugging apt.

This page used to carry its own package list. It no longer does, because two lists in two places
drift apart and then one of them is wrong. What you need is all in `system-setup.md`:

| You want | Section |
|---|---|
| The Docker image (recommended) — build + run | §1 |
| Installing natively on Ubuntu 24.04 | §2 |
| `ARCH` / `CROSS_COMPILE` and the toolchain prefix | §3 |
| A copy-paste check that your host is ready | §4 |
| Which kernel tree to clone, and how big/long it is | §5 |
| **"It failed and the error makes no sense"** — error → missing package | §6 |

---

## The two things worth repeating here

**1. A missing build dependency does not announce itself.** The kernel build almost never says
*"package X is missing"*. It fails somewhere unrelated, with a confusing error, partway through, and
people lose hours to it. Install everything up front and you skip the entire category. If you are
already staring at a nonsensical error, go straight to §6 of `system-setup.md`.

**2. `depmod` is the one that bites late.** It comes from the `kmod` package. If it is absent,
`make modules_install` prints a single easily-missed warning and **still exits with success** — your
modules land on the card unindexed, everything looks fine, and then `modprobe` cannot find them on the
board. You will meet this again in the modules lesson if you skip it now.

---

## Space and time, so you can plan

- **Disk:** a `--depth=1` clone of `rpi-6.18.y` is **~2.0 GB**; a full `Image modules dtbs` build
  roughly doubles it. Allow ~10 GB.
- **Time:** about **120 minutes of CPU time** — so ~60 min on 2 cores, ~15 min on 8, ~4 min on 32.
  Always `-j$(nproc)`, and start it before you need the result.

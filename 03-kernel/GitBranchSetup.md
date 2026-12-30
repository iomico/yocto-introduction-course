# Git Branch Setup

```bash
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git remote add upstream https://github.com
error: remote upstream already exists.
sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git fetch upstream
remote: Enumerating objects: 4, done.
remote: Counting objects: 100% (1/1), done.
remote: Total 4 (delta 0), reused 0 (delta 0), pack-reused 3 (from 1)
Unpacking objects: 100% (4/4), 5.14 KiB | 438.00 KiB/s, done.
From https://github.com/iomico/yocto-introduction-course
 * [new branch]      l3-homework -> upstream/l3-homework

sandeep@sandeep-VirtualBox:~/Downloads/iomicoYoctoEmbeddedLinuxCourse/yocto-introduction-course$ git checkout -b l3-homework upstream/l3-homework

Branch 'l3-homework' set up to track remote branch 'l3-homework' from 'upstream'.

Switched to a new branch 'l3-homework'
```

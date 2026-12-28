User Mode Linux
===============

Building the Linux Kernel in User Mode Linux (see `make-uml.sh`), allows
testing the `initrd` and the image for the boot device indepedently from the
MicroVM kernel and/or QEMU.

The other plan I have for it is as a way to bootstrap a system without root,
with the ideas of using UML to run `debootstrap` for Debian and `apk` for
Alpine to install directly a prepared image that is configured as `udb0`.

## Quick Start
```
./linux-uml mem=512M initrd=bbmicrovm-initramfs rdinit=/bin/sh  panic=-1 con=null con0=fd:0,fd:11
```

TODO: Network support
- Consider using [umnet.c][1] and `passt`.

[1]: https://github.com/zalexdev/linux-um-arm64/blob/um-arm64/tools/um-arm64/harness/umnet.c


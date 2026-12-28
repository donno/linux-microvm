User Mode Linux
===============

Building the Linux Kernel in User Mode Linux (see `make-uml.sh`), allows
testing the `initrd` and the image for the boot device independently from the
MicroVM kernel and/or QEMU.

The other plan I have for it is as a way to bootstrap a system without root,
with the ideas of using UML to run `debootstrap` for Debian and `apk` for
Alpine to install directly a prepared image that is configured as `udb0`.

## Quick Start
```
./linux-uml mem=512M initrd=bbmicrovm-initramfs rdinit=/bin/sh  panic=-1 con=null con0=fd:0,fd:11
```
## Networking

* TODOs
    * Consider using [umnet.c][1] and `passt`.
    * Consider setting up `dnsmasq` on the host so when (`udhcpc -i vec0 -q`)
    runs in the guest, somethign like this:
    ```
    dnsmasq \
    --interface=tap0 \
    --bind-interfaces \
    --except-interface=lo \
    --dhcp-range=10.77.0.2,10.77.0.10,12h \
    --dhcp-option=option:router,10.77.0.1 \
    --dhcp-option=option:dns-server,1.1.1.1,8.8.8.8 \
    --no-daemon
    ```
    ** Setup `ip=dhcp` to auto-configure it.

### vec0 / tap

* Add `vec0:transport=tap,ifname=tap0`
* On host
    ```
    sysctl -w net.ipv4.ip_forward=1
    iptables -t nat -A POSTROUTING -s 10.77.0.0/24 -o eth0 -j MASQUERADE
    ip tuntap add dev tap0 mode tap user <username>
    ip addr add 10.77.0.1/24 dev tap0
    ip link set tap0 up
    # Needed for WSL2 (in thsi case the host is the WSL2 distribution).
    iptables -I FORWARD -i tap0 -o eth0 -j ACCEPT
    iptables -I FORWARD -i eth0 -o tap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
    ```
    * eth0 might be something different depending on host network
* Inside guest
    ```
    ip link set vec0 up
    ip addr add 10.77.0.2/24 dev vec0
    ip route add default via 10.77.0.1
    printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > /etc/resolv.conf
    ```
    * If the route is already added use `ip route replace default via 10.77.0.1 dev vec0` to replace it.

## Troubleshooting
If there is a problem with `Unknown kernel command line parameters "ip=...``,
it is because kernel-level IP autoconfiguration (CONFIG_IP_PNP) is disabled.

Enable it with `/linux/scripts/config  --enable IP_PNP --file uml.config` or
use `menuconfig`

## Ubuntu Netboot
```
curl --output initrd-ubuntu26.04.1-netboot https://mirror.aarnet.edu.au/pub/ubuntu/releases/26.04.1/netboot/amd64/initrd
truncate -s 20G "$HOME/ubuntu-disk.img"
# dd if=/dev/zero of="$HOME/ubuntu-disk.img" bs=1M count=20480
~/linux-uml mem=4G \
  ubd0="$HOME/ubuntu-disk.img" \
  initrd="$HOME/initrd-ubuntu26.04.1-netboot" \
  root= \
  rdinit=/init \
  net.ifnames=0 \
  vec0:transport=tap,ifname=tap0,gro=1,depth=128 \
  ip=10.77.0.2::10.77.0.1:255.255.255.0:ubuntu-uml:vec0:off:8.8.8.8 \
  url=https://mirror.aarnet.edu.au//pub/ubuntu/releases/26.04/ubuntu-26.04-live-server-amd64.iso
```

* `net.ifnames=0` prevents systemd  renaming `vec0`.
* Consider setting `CONFIG_BLK_DEV_NBD=y`  and installing `ndb-client` to
* Not what I was hoping for, it simply lets load the ISO from the network. I
  was hoping for more of a net installer.

## Debian Netboot
```
curl --output debian-bookworm-netboot-initrd.gz https://mirror.aarnet.edu.au/pub/debian/dists/bookworm/main/installer-amd64/current/images/netboot/debian-installer/amd64/initrd.gz
gunzip debian-bookworm-netboot-initrd.gz
~/linux-uml mem=4G \
  ubd0="$HOME/ubuntu-disk.img" \
  initrd="$HOME/debian-bookworm-netboot-initrd" \
  root= \
  rdinit=/init \
  net.ifnames=0 \
  vec0:transport=tap,ifname=tap0,gro=1,depth=128 \
  ip=10.77.0.2::10.77.0.1:255.255.255.0:ubuntu-uml:vec0:off:8.8.8.8
```

[1]: https://github.com/zalexdev/linux-um-arm64/blob/um-arm64/tools/um-arm64/harness/umnet.c
[2]: https://askubuntu.com/questions/16913/how-to-boot-from-a-debootstrap-based-install


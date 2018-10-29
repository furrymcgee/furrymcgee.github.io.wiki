#!/bin/sh

: DEBIAN_FRONTEND=noninteractive apt install --yes --no-install-recommends kvmtool btrfs-progs
: cd $(mktemp -d)
: wget -c -r -nc -np -nH -nd -P amd64 http://cdn-fastly.deb.debian.org/debian/dists/stable/main/installer-amd64/current/images/netboot/debian-installer/amd64/
: sysctl net.ipv4.ip_forward=1
: brctl addif br0 tap0
: ifconfig tap0 0

# setup disk image
dd count=0 seek=6M of=disk.img

lkvm run -n -d disk.img -k amd64/linux -i amd64/initrd.gz -p 'root=/dev/vda auto=true priority=critical url=tftp://192.168.33.100/preseed.cfg'

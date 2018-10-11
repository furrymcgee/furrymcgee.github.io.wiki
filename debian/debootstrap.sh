#!/bin/bash
# Debian debootstrap and schroot
# Some virtual guests are missing a kernel module for mounting iso images as loop device.
# This requires fuseiso package.
cd /tmp
apt install debootstrap schroot fuseiso -y

wget --continue --no-check-certificate https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso 

cat > /etc/schroot/chroot.d/schroot.conf <<-EOF
	# schroot chroot definitions.
	# See schroot.conf(5) for complete documentation of the file format.
	[default]
	description=Debian
	type=directory
	directory=$PWD
	preserve-environment=false
	groups=sudo
EOF

cd $(mktemp -d)
fuseiso $OLDPWD/debian-testing-amd64-netinst.iso .

cd $(mktemp -d)
chmod 755 .
debootstrap --verbose --include=perl,sudo --verbose --no-check-gpg testing . file://$OLDPWD
cp -av /lib/modules lib/
cp -av /boot/vmlinuz-*-amd64 boot/
# debootstrap --verbose --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian

exit

TERM=linux EDITOR=vi schroot -- sudo bash -e -l -i -x -o vi <<-APT
cat > /etc/apt/sources.list <<-EOF
	deb http://deb.devuan.org/merged ascii main
EOF
wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
dpkg -i devuan-keyring*
apt update
apt install --assume-yes supermin kvmtool
APT

cd $(mktemp -d)
bash <<-'BASH'
	supermin --verbose --prepare --use-installed -o supermin.d busybox bash
	cat > init <<EOF
	#!/bin/sh
	/bin/busybox --install -s
	mount -t proc /proc /proc
	mount -t sysfs /sys /sys
	echo Welcome to supermin!
	TERM=ansi exec bash -i -l
	EOF

	chmod +x init
	tar zcf supermin.d/init.tar.gz ./init

	supermin --verbose --build supermin.d -f ext2 -o appliance.d
BASH

schroot -- sudo lkvm run -n -k /tmp/tmp.4SnaPwtJMv/appliance.d/kernel -i /tmp/tmp.4SnaPwtJMv/appliance.d/initrd  -d /tmp/tmp.4SnaPwtJMv/appliance.d/root -p 'root=/dev/vda'



#!/bin/bash
# Devuan debootstrap and schroot

cd $(mktemp -d)
apt install --yes debootstrap schroot
wget --continue --no-check-certificate --output-document ../devuan_ascii_2.0.0_amd64_netinst.iso \
	ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_netinst.iso
mount ../devuan*netinst.iso .

cd $(mktemp -d)
cat > /etc/schroot/chroot.d/schroot.conf <<-EOF
	# schroot chroot definitions.
	# See schroot.conf(5) for complete documentation of the file format.
	[default]
	description=Debian
	type=directory
	directory=$PWD
	preserve-environment=false
	groups=sudo
	#union-type=overlay
EOF

bash -ex <<-'BASH'
	#chmod 755 .
	debootstrap --verbose --include=wget,sudo --verbose --no-check-gpg testing . file://$OLDPWD
	cp -av /lib/modules lib/
	cp -av /boot/vmlinuz-*-amd64 boot/
	# debootstrap --verbose --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian
BASH

umount $OLDPWD
rmdir $OLDPWD


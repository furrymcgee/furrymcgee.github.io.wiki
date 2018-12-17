#!/bin/bash
# Devuan debootstrap and schroot
# TODO: Build a iso and include dpkg-dev

cd $(mktemp -d)

apt-get install --yes debootstrap schroot fuseiso

wget --continue --no-check-certificate --directory-prefix=/tmp \
	ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso
	# https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso

fuseiso /tmp/de*.iso .

cd $(mktemp -d)
chmod 755 .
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

bash -e <<-BASH
	debootstrap \
		--no-check-gpg \
		--exclude=$( paste -s -d, <<-'EXCLUDE'
				libsystemd0
				systemd
				systemd-sysv
			EXCLUDE
		) \
		--include=$( paste -s -d, <<-'INCLUDE'
				apt-utils
				bsdutils
				bzip2
				file
				libc6
				less
				locales
				mawk
				nano
				openssh-client
				openssh-server
				sudo
				vim
				wireless-tools
				wpasupplicant
				xz-utils
			INCLUDE
		) \
			testing . file://$OLDPWD 
			#testing . http://deb.devuan.org/merged

	cp -a /lib/modules lib/
	cp -a /boot/vmlinuz-*-amd64 boot/
	# debootstrap --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian
BASH

umount $OLDPWD
rmdir $OLDPWD

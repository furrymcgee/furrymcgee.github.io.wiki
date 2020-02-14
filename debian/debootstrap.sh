#!/bin/bash
# Devuan debootstrap and schroot

# set -o physical
cd -P "$(mktemp -d)" || exit 1

apt-get install --yes debootstrap schroot fuseiso

locate devuan_jessie_1.0.0_i386_CD.iso |
xargs -r -I@ cp -avu @ ..

wget --continue --no-check-certificate --directory-prefix=.. \
	https://files.devuan.org/devuan_jessie/installer-iso/devuan_jessie_1.0.0_i386_CD.iso
	# https://files.devuan.org/devuan_ascii/installer-iso/devuan_ascii_2.1_i386_cd-1.iso
	# ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_i386_cd-1.iso
	# ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso
	# ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso
	# https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso

fuseiso ../devuan_jessie*.iso .

cd -P "$(mktemp -d)" || exit 2
chmod 755 .
sed -i /etc/schroot/default/fstab \
	-e /home\\\|tmp/s%^/%#/%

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
	setup.fstab=default/fstab
EOF

bash -ex <<-BASH
	debootstrap \
		--arch=i386 \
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
			stable . file://$OLDPWD 
			#testing . http://deb.devuan.org/merged

	#< $OLDPWD/initrd.gz gunzip -c | cpio -i
	#cp -a /lib/modules lib/
	#cp -a /boot/vmlinuz-* boot/
	#cp -avu $OLDPWD/boot/* boot/
	# debootstrap --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian
	cp -avu ../devuan_jessie_1.0.0_i386*iso tmp
BASH

umount $OLDPWD
rmdir $OLDPWD

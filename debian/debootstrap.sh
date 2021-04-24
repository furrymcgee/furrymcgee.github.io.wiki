#!/bin/bash
# Devuan debootstrap and schroot

# set -o physical
cd -P "$(mktemp -d)" || exit 1

apt-get install --yes debootstrap schroot ca-certificates

locate -r devuan_ascii_2.1_i386_cd-1.iso |
xargs -r -I@ cp -avu @ ..

wget --continue --directory-prefix=.. \
	https://files.devuan.org/devuan_ascii/installer-iso/devuan_ascii_2.1_i386_cd-1.iso
	#https://files.devuan.org/devuan_jessie/installer-iso/devuan_jessie_1.0.0_i386_CD.iso
	# ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_i386_cd-1.iso
	# ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso
	# ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso
	# https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso

mount ../devuan_*.iso .

cd -P "$(mktemp -d)" || exit 2
chmod 755 .
sed -i /etc/schroot/default/fstab \
	-e /home\\\|tmp/s%^/%#/%

cat > /etc/schroot/chroot.d/$(basename $PWD).conf <<-EOF
	# schroot chroot definitions.
	# See schroot.conf(5) for complete documentation of the file format.
	[$(basename $PWD)]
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
				ca-certificates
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
			ascii . file://$OLDPWD 
			#testing . http://deb.devuan.org/merged

BASH

umount $OLDPWD
rmdir $OLDPWD


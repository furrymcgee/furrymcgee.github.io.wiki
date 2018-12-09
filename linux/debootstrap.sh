#!/bin/bash
# Devuan debootstrap and schroot
# TODO: Build a iso and include dpkg-dev

cd $(mktemp -d)
chmod 777 .

apt-get install --yes debootstrap schroot

wget --continue --no-check-certificate --output-document ../devuan_ascii_2.0.0_amd64_cd-1.iso \
	ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso

mount ../devuan*cd-1.iso .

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

bash -ex <<-BASH
	debootstrap \
		--no-check-gpg \
		--exclude=$( paste -s -d, <<-'EXCLUDE'
				libsystemd0
				systemd
				systemd-sysv
			EXCLUDE
		) \
		--include=$( paste -s -d, <<-'INCLUDE'
				alsa-utils
				apt-utils
				bsdutils
				btrfs-tools
				bzip2
				debhelper
				devuan-baseconf
				devuan-keyring
				dpkg-dev
				file
				gcc-6
				libc6
				less
				locales
				man-db
				mawk
				mlocate
				nano
				openssh-client
				openssh-server
				rsync
				screen
				sudo
				vim
				wget
				wireless-tools
				wpasupplicant
				xz-utils
				zsh
			INCLUDE
		) \
			testing . file://$OLDPWD \

	cp -a /lib/modules lib/
	cp -a /boot/vmlinuz-*-amd64 boot/
	# debootstrap --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian
BASH

umount $OLDPWD
rmdir $OLDPWD


#!/bin/bash

cd /tmp/devuan-sdk || exit 1
apt-get update

[[ -d sources ]] || (
	mkdir sources &&
	cd sources
	apt-get source \
		debian-installer \
		debootstrap \
		devuan-baseconf \
		devuan-keyring \
		debian-keyring
)

zsh -e 2>&1 <<-'EOF' | tee log
	source sdk || exit 1
	mirror=http://deb.devuan.org/merged
	mirror=ftp://localhost/debian/
	chroot_variant=buildd
	chroot_arch=amd64
	release=testing
	version=2.0.0
	iso_type=netinst-quick

	rm -rf chroot
	rm -rf ../../etc/schroot/chroot.d/devuan-amd64

	cat > /etc/apt/sources.list <<-'APT'
		deb [trusted=yes] ftp://localhost/debian testing main 
	APT
	apt update
	mkdir chroot
	chroot-create first

	(
		cd /tmp &&
		schroot -c devuan-amd64 -- sh /debootstrap/debootstrap --second-stage
	)

	rm -rf stage builds
	mkdir stage builds
	mkdir chroot/amd64/usr/src/orig-iso
	cp -av /tmp/devuan*.iso \
		chroot/amd64/usr/src/orig-iso/devuan-$release-$chroot_arch-$version-netboot.iso
	iso-import

	cat > chroot/amd64/etc/apt/sources.list <<-'APT'
		deb [trusted=yes] ftp://localhost/debian testing main 
	APT

	schroot -c devuan-amd64 -- apt-get update

	: sed -i sources/debian-installer-*/build/config/common \
		-e s/pkgmaster/deb/ \
		-e s/ascii/testing/ \

	: iso-build-installer build_cdrom_isolinux
	: iso-make
EOF

# DEBIAN_FRONTEND=noninteractive schroot -p 

#PATH=util:$PATH make ./stamps/get_udebs-cdrom_isolinux-stamp SUBARCH= MEDIUM=cdrom FLAVOUR=isolinux
#schroot -c devuan-amd64 -d /usr/src/${src_name}-${orig_ver}/build make build_cdrom_isolinux
#debootstrap --variant=buildd --verbose --include=$(paste -s -d, include) --components=main --no-check-gpg --no-resolve-deps ascii /tmp/devuan-sdk/chroot/amd64 ftp://localhost/debian/


#chroot-create third

: bash <<-'EOF'
	source /usr/share/debootstrap/functions
	get_debs Priority: important
EOF


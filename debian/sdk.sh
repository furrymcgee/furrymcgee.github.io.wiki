#!/bin/sh
# build iso image with devuan-sdk
3<&0 \
0<<-'SHELL' \
6<<-'SOURCES' \
7<<-'SDK' \
8<<'PATCH' \
bash
	cat > /etc/apt/sources.list <&6

	apt-get update
	apt-get install --yes git
	cat > .gitconfig <<-'GIT'
		[user]
			name = root
			email = root@localhost
	GIT

	[[ -d devuan-sdk ]] || 
	git clone https://git.devuan.org/devuan/devuan-sdk 
	cd devuan-sdk || exit 1
	git reset --hard 2b9287a
	git am <&8 || { 
		git am --abort
		exit 1
	}

	exec zsh <&7
SHELL

	#deb [trusted=yes] ftp://localhost/debian testing main 
	#deb-src [trusted=yes] ftp://localhost/debian testing main 
	deb [trusted=yes] http://deb.devuan.org/merged ascii main
	deb-src [trusted=yes] http://deb.devuan.org/merged ascii main
	deb [trusted=yes] http://deb.devuan.org/merged ascii-backports main
	deb-src [trusted=yes] http://deb.devuan.org/merged ascii-backports main
	deb [trusted=yes] http://deb.devuan.org/merged testing main
	deb-src [trusted=yes] http://deb.devuan.org/merged testing main
	deb [trusted=yes] http://deb.devuan.org/merged unstable main
	deb-src [trusted=yes] http://deb.devuan.org/merged unstable main
SOURCES
	# sudo TERM=linux schroot -d/root/devuan-sdk -- zsh
	source sdk || exit 1
	mirror=ftp://localhost/debian/
	mirror=http://deb.devuan.org/merged
	chroot_variant=buildd
	chroot_arch=amd64
	release=unstable
	version=2.0.0
	iso_type=netinst-auto
	src_name=debian-installer
	orig_ver=20181231+devuan1
	init
	: init-repos

	# chroot and debootstrap
	[ -r ../devuan-amd64.tgz ] || {
		# todo cache a local repository
		apt-get update
		apt-get install --yes debootstrap
		chroot-create first
		schroot \
			--directory=/root \
			--chroot=devuan-amd64 \
			-- sh /debootstrap/debootstrap --second-stage

		# builds
		mkdir -p stage builds/amd64/{sysvinit,devuan-{keyring,baseconf}}

		cat > chroot/amd64/etc/apt/apt.conf.d/00testing <<-'RELEASE'
			APT::Default-Release "testing";
			Dpkg::Options {"--force-confnew";};
		RELEASE

		cat > chroot/amd64/etc/apt/sources.list <<-'APT'
			#deb [trusted=yes] ftp://localhost/debian testing main 
			#deb-src [trusted=yes] ftp://localhost/debian testing main 
			deb [trusted=yes] http://deb.devuan.org/merged testing main
			deb-src [trusted=yes] http://deb.devuan.org/merged testing main
		APT

		schroot --chroot devuan-amd64 --directory=/root -- apt-get update
		tar czf ../devuan-amd64.tgz chroot/amd64
	} && rm -rf chroot && tar xf ../devuan-amd64.tgz
	mkdir -p chroot/amd64/usr/src/orig-iso
	cp -av /tmp/de*.iso \
		chroot/amd64/usr/src/orig-iso/devuan-$release-$chroot_arch-$version-netboot.iso

	# iso
	seed $iso_type
	iso-import
	iso-build-installer
	: build-deps
	: build-clean
	: build-sync
	: build-pack-orig
	: build-pack-debian
	: build-start
	: build-finish
	iso-seed
	: iso-index
	iso-make

	#schroot -c devuan-amd64 -d /usr/src/${src_name}-${orig_ver}/build make build_cdrom_isolinux
	#script -c "exec bash -exc 'PATH=util:$PATH make ./stamps/get_udebs-cdrom_isolinux-stamp SUBARCH= MEDIUM=cdrom FLAVOUR=isolinux -C /usr/src/debian-installer-20180414+devuan1/build'"
	# debootstrap --variant=buildd --verbose --include=bzip2,less,dialog,zsh,sysvinit,debian-keyring,devuan-keyring,apt-utils,fakeroot,e2fsprogs,curl,file, --exclude=libsystemd0,systemd,systemd-sysv --components=main --foreign --arch amd64 --no-check-gpg testing ../devuan-sdk/chroot/amd64 ftp://localhost/debian/

	# qemu-system-x86_64 -m 1G -nographic -cdrom iso/devuan-testing-amd64-netinst-auto.iso --enable-kvm -kernel iso/mnt/install.amd/vmlinuz -initrd iso/mnt/install.amd/initrd.gz  -append 'console=ttyS0 auto=true priority=critical'
SDK
From 01595140931e107cefe0a8257c583f7800f17689 Mon Sep 17 00:00:00 2001
From: furrymcgee <furrymcgee@lippydanger.jumpingcrab.com>
Date: Wed, 19 Dec 2018 20:03:03 +0100
Subject: [PATCH] index on master: 2b9287a typo for markdown formatting

---
 zlibs/build | 3 ++-
 zlibs/iso   | 8 ++++----
 2 files changed, 6 insertions(+), 5 deletions(-)

diff --git a/zlibs/build b/zlibs/build
index 880c14e..d249e90 100755
--- a/zlibs/build
+++ b/zlibs/build
@@ -183,7 +183,7 @@ build-deps() {
         act "Installing dep: $d"
         schroot -c devuan-$chroot_arch -u root \
             -d /usr/src \
-            -- apt-get --force-yes -y install $d
+            -- apt-get -y install $d
 
     done
 
@@ -205,6 +205,7 @@ build-clean() {
             rm -rf $R/chroot/$chroot_arch/usr/src/$src_name-${orig_ver}
     }
 
+    return 0
 }
 
 build-sync() {
diff --git a/zlibs/iso b/zlibs/iso
index 989a826..84803f0 100755
--- a/zlibs/iso
+++ b/zlibs/iso
@@ -66,7 +66,7 @@ iso-del-package() {
     req=(release chroot_arch iso_type)
     iso=usr/src/devuan-iso/$release-$chroot_arch-$iso_type
     pname=$1
-    freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
+    #freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
     reqck || return $?
 
     notice "Deleting package from $release $chroot_arch $iso_type: $pname"
@@ -79,7 +79,7 @@ iso-add-package() {
     req=(release chroot_arch iso_type)
     iso=usr/src/devuan-iso/$release-$chroot_arch-$iso_type
     pname=$1
-    freq=($R/builds/${chroot_arch}/$pname $R/chroot/$chroot_arch/$iso/initrd.gz)
+    #freq=($R/builds/${chroot_arch}/$pname $R/chroot/$chroot_arch/$iso/initrd.gz)
     reqck || return $?
 
     notice "Adding package to $release $chroot_arch $iso_type: $pname"
@@ -104,7 +104,7 @@ iso-add-preseed() {
     fn iso-add-preseed
     req=(chroot_arch)
     iso=usr/src/devuan-iso/$release-$chroot_arch-$iso_type
-    freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
+    #freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
     reqck || return $?
 
 
@@ -407,7 +407,7 @@ iso-index iso-prepare() {
     req=(release chroot_arch)
     root=$R/chroot/$chroot_arch
     iso=usr/src/devuan-iso/$release-$chroot_arch-$iso_type
-    freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
+    #freq=($R/chroot/$chroot_arch/$iso/initrd.gz)
     reqck || return $?
 
     notice "Indexing all packages inside the iso"
-- 
2.19.2

PATCH


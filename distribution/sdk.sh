#!/usr/bin/zsh
# https://git.devuan.org/devuan/devuan-sdk

# init
source sdk || exit 1
mirror=ftp://localhost/debian/
mirror=http://deb.devuan.org/merged
chroot_variant=buildd
chroot_arch=amd64
release=testing
version=2.0.0
iso_type=netinst-auto
src_name=debian-installer
orig_ver=20181207+devuan1
init
: init-repos

# chroot and debootstrap
rm -rf chroot
rm -rf /etc/schroot/chroot.d/devuan-amd64
mkdir chroot
chroot-create first
schroot \
	--directory=/root \
	--chroot=devuan-amd64 \
	-- sh /debootstrap/debootstrap --second-stage

# builds
rm -rf stage builds
mkdir -p stage builds/amd64/{sysvinit,devuan-{keyring,baseconf}}
rm -rf chroot/amd64/usr/src/orig-iso
mkdir chroot/amd64/usr/src/orig-iso
cp -av /tmp/de*.iso \
	chroot/amd64/usr/src/orig-iso/devuan-$release-$chroot_arch-$version-netboot.iso
cat > chroot/amd64/etc/apt/sources.list <<-'APT'
	deb [trusted=yes] ftp://localhost/debian testing main 
	deb-src [trusted=yes] ftp://localhost/debian testing main 
	deb http://deb.devuan.org/merged testing main
	deb-src http://deb.devuan.org/merged testing main
APT
cat > chroot/amd64/etc/apt/apt.conf.d/00testing <<-'APT'
	APT::Default-Release "testing";
	Dpkg::Options {"--force-confnew";};
APT
schroot --chroot devuan-amd64 --directory=/root -- \
	apt-get update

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
: bash <<-'EOF'
	source /usr/share/debootstrap/functions
	get_debs Priority: important
EOF

# fuseiso iso/*.iso iso/mnt
# qemu-system-x86_64 -m 1G -nographic -cdrom iso/devuan-testing-amd64-netinst-auto.iso --enable-kvm -kernel iso/mnt/install.amd/vmlinuz -initrd iso/mnt/install.amd/initrd.gz  -append 'console=ttyS0 auto=true priority=critical'

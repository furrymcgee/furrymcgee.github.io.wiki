#!/bin/sh
# Install Debian or openSUSE over network.
# The openSUSE installer does not download any packages!

cd $(mktemp -d) && cd ..
dd count=0 seek=6M of=disk.img

# openSUSE current remote installation
# https://en.opensuse.org/SDB:Remote_installation
# https://doc.opensuse.org/projects/autoyast/
# https://www.suse.com/documentation/sles-12/singlehtml/book_autoyast/book_autoyast.html
rsync -av rsync://ftp1.nluug.nl/opensuse/distribution/openSUSE-current/repo/oss/{boot,repodata} .
cp -auv boot/x86_64/loader/linux linux
xz -d > initrd < boot/x86_64/loader/initrd

dd count=0 seek=6M of=disk.img
/sbin/sfdisk disk.img <<-SFDISK
	label: gpt
	label-id: AEAC0760-DD9D-4868-9DE3-84A68FBB0C0D
	device: disk.img
	unit: sectors
	first-lba: 34
	last-lba: 6291422

	disk.img1 : start=2048, size=6289375, type=0FC63DAF-8483-4772-8E79-3D69D8477DE4, uuid=4B5894FB-0DC8-4B4A-BF43-EB3C1CB15943, name="Linux filesystem"

SFDISK

losetup --find --show --partscan disk.img | \
	while read; do
		mkfs.btrfs ${REPLY}p1
		mount ${REPLY}p1 $OLDPWD
		cd - && \
			btrfs subvolume create ROOT && \
			btrfs subvolume snapshot -r ROOT $(date -Ih)
		cd - && \
			cp -a boot repodata $OLDPWD && \
			umount $OLDPWD && \
			rmdir $OLDPWD && \
			losetup -d $REPLY
	done

exec lkvm run -n -m1000 -d disk.img -k linux -i initrd -p '
	root=/dev/vda1
'
	#autoyast=default
	#install=hd:/?device=vda1

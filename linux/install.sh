#!/bin/bash
DEBIAN_FRONTEND=noninteractive apt install --yes --no-install-recommends qemu kvmtool bridge-utils util-linux mount btrfs-progs qemu-utils at

shopt -s nullglob

cd $(mktemp -d) && cd ..

# openSUSE or Devuan
: wget --continue --no-check-certificate \
	http://download.opensuse.org/distribution/openSUSE-current/jeos/openSUSE-Leap-15.0-JeOS.x86_64-15.0.1-kvm-and-xen-Snapshot20.99.qcow2 
	# https://mirror.leaseweb.com/devuan/devuan_ascii/virtual/devuan_ascii_2.0.0_amd64_qemu.qcow2.xz
	# http://download.opensuse.org/tumbleweed/iso/openSUSE-Tumbleweed-KDE-Live-x86_64-Snapshot20181112-Media.iso || true

[ openSUSE*iso ] && {
	mount openSUSE* $OLDPWD
	cp -a $OLDPWD/boot .
	mv boot/x86_64/loader/linux boot/vmlinuz.amd64
	mv boot/x86_64/loader/initrd boot/initrd.amd64 
	[ openSUSE*Live* ] && {
		mount $OLDPWD/LiveOS/squashfs.img $OLDPWD
		cp $OLDPWD/LiveOS/rootfs.img .
		umount $OLDPWD
	}
	umount $OLDPWD
}

echo devuan*.qcow2.xz | xargs -r xz -d -f -k
echo *.qcow2 | xargs -I@ -r qemu-img convert @ rootfs.img
echo devuan*.qcow2 | xargs -r rm

losetup --find --show --partscan rootfs.img | \
	while read; do
		[ openSUSE*Live* ] && mount ${REPLY} $OLDPWD
		[ openSUSE*JeOS* ] && mount ${REPLY}p3 $OLDPWD
		# https://git.busybox.net/busybox/tree/examples/inittab
		[ devuan* ] && mount ${REPLY}p1 $OLDPWD && \
			sed -i $OLDPWD/etc/inittab -e \
				'/^1:2345:respawn:/s/38400 tty1/-L ttyS0 9600 vt100/' 

		cp -a $OLDPWD/boot . &&
			umount $OLDPWD && \
			rmdir $OLDPWD && \
			losetup -d $REPLY
	done

at NOW+1min <<-'EOF'
	sysctl net.ipv4.ip_forward=1
	ifconfig tap0 0
	brctl addif br0 tap0 eth0
EOF

[ devuan* ] && { \
	exec lkvm run \
		-n \
		-m 2000 \
		-d rootfs.img \
		-k boot/vmlinuz-4.9.0-6-* \
		-i boot/initrd.img-4.9.0-6-* \
		-p 'root=/dev/vda1 console=ttyS0'
} || \
[ openSUSE*JeOS* ] && { \
	rename s/$/.xz/ boot/initrd*default
	xz -d boot/*.xz
	exec lkvm run -n -m2000 \
		-d rootfs.img \
		-k boot/vmlinuz-4.12.14-lp150.12.25-default \
		-i boot/initrd-4.12.14-lp150.12.25-default \
		-p 'root=/dev/vda3 rw'
} || \
[ openSUSE*Live* ] && { \
	exec lkvm run \
		-n \
		-m 2000 \
		-d rootfs.img \
		-k boot/vmlinuz*amd64 \
		-i boot/initrd*amd64 \
    	-p 'initrd=initrd splash=silent quiet root=/dev/vda rd.live.image rd.live.overlay.persistent rd.live.overlay.cowfs=ext4 mediacheck=0 plymouth.enable=0 showopts'
}

# sysctl net.ipv4.ip_forward=1 && ifconfig tap0 0 && brctl addif br0 tap0

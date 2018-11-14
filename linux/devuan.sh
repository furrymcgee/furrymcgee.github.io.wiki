#!/bin/sh
: DEBIAN_FRONTEND=noninteractive apt install --yes --no-install-recommends kvmtool btrfs-progs
sysctl net.ipv4.ip_forward=1
: brctl addif br0 tap0
: ifconfig tap0 0


cd $(mktemp -d) && cd ..

# Devuan ascii iso installation
wget --continue --no-check-certificate \
	ftp://mirror.leaseweb.com/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_netinst.iso
	#https://mirror.leaseweb.com/devuan/devuan_ascii/minimal-live/devuan_ascii_2.0.0_amd64_minimal-live.iso

[ devuan*iso ] && cd - && mount ../devuan*iso . && cd - && \
	bash -ex <<-'EOF'
		shopt -s nullglob
		cp -av $OLDPWD/{boot,live,install.amd}*/{vmlinuz,initrd*,*.squashfs} .
		umount $OLDPWD && rmdir $OLDPWD
		rename s/img/xz/ *.img
		echo *.xz | xargs -r xz -d -f
	EOF

exec lkvm run -n -d *.squashfs -k vmlinuz -i initrd*

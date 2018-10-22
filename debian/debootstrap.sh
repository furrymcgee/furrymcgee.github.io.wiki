#!/bin/bash
# Debian debootstrap and schroot
# Some virtual guests are missing a kernel module for mounting iso images as loop device.

# This requires fuseiso package.
#cd /tmp
#apt install debootstrap schroot fuseiso -y
#
#wget --continue --no-check-certificate https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso 

cd $(mktemp -d)
mount $OLDPWD/devuan*iso .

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
EOF

bash -ex <<-'BASH'
	chmod 755 .
	debootstrap --verbose --include=sudo --verbose --no-check-gpg testing . file://$OLDPWD
	cp -av /lib/modules lib/
	cp -av /boot/vmlinuz-*-amd64 boot/
	# debootstrap --verbose --keyring=/usr/share/keyrings/archive-keyring.gpg --no-check-gpg sid . file:///var/cache/apt/debian
BASH

TERM=linux EDITOR=vi schroot -- bash -e -l -i -x -o vi <<-APT
cat > /etc/apt/sources.list <<-EOF
	deb http://deb.devuan.org/merged ascii main
EOF
wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
dpkg -i devuan-keyring*
apt update
apt install --assume-yes supermin kvmtool bash man busybox samba udhcpc strace ncurses-term ncurses-bin samba smbclient cifs-utils
APT

exit

schroot -- bash -i -l -o vi

cd $(mktemp -d)
bash <<-'BASH'
	supermin --verbose --prepare --use-installed -o supermin.d busybox mount bash udhcpc strace samba file bsdutils mailutils coreutils tzdata ncurses-bin ncurses-term eudev net-tools hostname
	cat > init <<EOF
	#!/bin/bash
	# users and groups
	groupadd -g 0  root
	useradd -u 0 -g 0 -d /root root
	useradd nobody
	hostname samba
	# devices
	mknod -m 666 /dev/null c 1 3
	mknod -m 666 /dev/zero c 1 5
	chown root:root /dev/null /dev/zero
	mknod -m 666 /dev/random c 1 8
	mknod -m 666 /dev/urandom c 1 9
	chown root:root /dev/random /dev/urandom

	mount -t proc /proc /proc
	mount -t sysfs /sys /sys
	busybox --install -s
	# lo
	ifconfig lo 127.0.0.1
	ifconfig eth0 up
	udhcpc eth0
	ln -s /usr/share/zoneinfo/UTC /etc/localtime
	cp /usr/share/samba/smb.conf /etc/samba/smb.conf
	cat >> /etc/samba/smb.conf <<'SMB'
	[pub]
		comment = Some useful files
		read only = yes
		path = /tmp
		guest ok = yes
		browsable = yes
		guest account = nobody
		guest only = yes
	SMB
	/etc/init.d/samba start
	echo Welcome to supermin!
	exec bash -i -l -o vi
	EOF

	chmod +x init
	tar zcf supermin.d/init.tar.gz ./init

	supermin --verbose --build supermin.d -f ext2 -o appliance.d
BASH

schroot -- \
	sudo lkvm run -n -k appliance.d/kernel -i appliance.d/initrd  -d appliance.d/root -p 'root=/dev/vda'


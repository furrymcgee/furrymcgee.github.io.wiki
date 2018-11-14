#!/bin/sh
TERM=linux EDITOR=vi schroot -- bash -e -l -i -x -o vi <<-"EOT"
	update-alternatives --set editor /usr/bin/vim.tiny
	wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
	dpkg -i devuan-keyring*

	cat > /etc/apt/sources.list <<-EOF
		deb http://deb.devuan.org/merged ascii main
		deb-src http://deb.devuan.org/merged ascii main
		#deb http://deb.devuan.org/merged beowulf main
		#deb-src http://deb.devuan.org/merged beowulf main
		#deb http://deb.devuan.org/merged ceres main
		#deb-src http://deb.devuan.org/merged ceres main
	EOF

	apt update
	apt install --yes supermin kvmtool
	DEBIAN_FRONTEND=noninteractive apt install --option='APT::Get::Download-Only=false' --quiet --assume-yes bash man mount busybox strace ncurses-term ncurses-bin samba smbclient cifs-utils smbldap-tools ldap-utils udhcpc
	
	bash <<-'BASH'
		supermin --verbose --prepare --use-installed -o supermin.d busybox mount bash udhcpc strace samba file bsdutils mailutils coreutils tzdata ncurses-bin ncurses-term eudev net-tools hostname elogind smbclient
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
		ln -sf /usr/share/zoneinfo/UTC /etc/localtime
		cp /usr/share/samba/smb.conf /etc/samba/smb.conf
		cat >> /etc/samba/smb.conf <<'SMB'
		[pub]
			comment = Some useful files
			read only = no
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
EOT

exec lkvm run -n -k appliance.d/kernel -i appliance.d/initrd -d appliance.d/root -p 'root=/dev/vda'



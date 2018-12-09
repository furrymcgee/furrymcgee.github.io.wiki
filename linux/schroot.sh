#!/bin/bash
TERM=linux schroot -- bash <<-'EOT'
	chmod 777 /
	update-alternatives --set editor /usr/bin/vim.tiny

	wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
	#dpkg -i devuan-keyring*

	cat > /etc/apt/sources.list <<-EOF
		deb http://deb.devuan.org/merged ascii main
		deb-src http://deb.devuan.org/merged ascii main
		deb http://deb.devuan.org/merged testing main
		deb-src http://deb.devuan.org/merged testing main
	EOF

	cat > ~/.vimrc <<-'EOF'
		source $VIMRUNTIME/defaults.vim
		set background=light
		set number
		set paste
	EOF

	apt-get update &&
	apt-get purge --yes --allow-remove-essential sysvinit-core &&
	apt-get install --yes runit-init || exit 1

	DEBIAN_FRONTEND=noninteractive \
	xargs <<-EOF \
	apt-get install --yes --target-release=ascii \
			--option=APT::Default-Release=ascii
		apt-utils
		binutils
		busybox-static
		ca-certificates
		cgpt
		console-common
		curl
		debian-installer
		debian-keyring
		debootstrap
		devuan-keyring
		dhcpcd5
		dialog
		dpkg-dev
		e2fsprogs
		fake-hwclock
		fakeroot
		fbterm
		fuseiso
		git
		gnupg2
		htop
		iftop
		initramfs-tools
		iotop
		joe
		kpartx
		locales
		lynx
		makedev
		ntp
		parted
		pinthread
		schroot
		strace
		tmux
		u-boot-tools
		usbutils
		vifm
		vim-nox
		vsftpd
		wavemon
	EOF
EOT

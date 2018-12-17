#!/bin/bash
wget -P /tmp -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
TERM=linux schroot --directory=/root -- bash <<-'EOT'
	update-alternatives --set editor /usr/bin/vim.tiny

	dpkg -i /tmp/devuan-keyring*

	cat > /etc/apt/sources.list <<-EOF
		deb ftp://localhost/debian ascii main
		deb-src ftp://localhost/debian ascii main
		#deb http://deb.devuan.org/merged ascii main
		#deb-src http://deb.devuan.org/merged ascii main
		deb http://deb.devuan.org/merged testing main
		deb-src http://deb.devuan.org/merged testing main
	EOF

	cat > ~/.vimrc <<-'EOF'
		source $VIMRUNTIME/defaults.vim
		set background=light
		set number
		set paste
	EOF

	apt-get update
	: <<-'SKIP'
		apt-get purge --yes --allow-remove-essential sysvinit-core &&
		apt-get install --yes runit-init ||	
		exit 1
	SKIP

		# --target-release=t \
		# --option=APT::Default-Release=ascii
	DEBIAN_FRONTEND=noninteractive \
	xargs <<-EOF \
	apt-get install --yes \
		alsa-utils
		apt-utils
		binutils
		btrfs-progs
		busybox-static
		ca-certificates
		cgpt
		console-common
		curl
		debhelper
		debian-installer
		debian-keyring
		debootstrap
		devuan-baseconf
		devuan-keyring
		dhcpcd5
		dialog
		dpkg-dev
		e2fsprogs
		fake-hwclock
		fakeroot
		fbterm
		fuseiso
		gcc-6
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
		man-db
		mlocate
		ntp
		parted
		rsync
		schroot
		screen
		strace
		tmux
		u-boot-tools
		usbutils
		vifm
		vim-nox
		vsftpd
		wavemon
		wget
		zsh
	EOF
EOT

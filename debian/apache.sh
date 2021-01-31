#!/bin/bash
# Argument $1 file descriptor of cgi-bin
7<&$1 \
0<<-'SETUP' \
3<<-'APTINSTALL' \
4<<-'APTSOURCES' \
5<<-'PACKAGES' \
6<<-'CGIBIN' \
bash -ex
	
	bash -ex <&3

	# ftp
	[ -d /var/ftp ] || {
		mkdir /var/ftp
		#cp -av /tmp/de*.iso .
		sed -i /etc/vsftpd.conf \
			-e /^anonymous_enable=NO$/s/NO/YES/
	}

	chmod 555 /var/ftp
	sed -i /etc/vsftpd.conf -f - <<-'SEDSCRIPT'
		/^anonymous_enable=NO$/s/NO/YES/
		/#write_enable=YES$/s/^.//
		/#anon_upload_enable=YES$/s/^.//
	SEDSCRIPT

	[ -d work ] && {
		fuseiso -p de*.iso iso
		mount \
			-t overlay \
			-o ro \
			-o lowerdir=iso \
			-o upperdir=debian \
			-o workdir=work \
			overlay /srv/ftp
	}

	<<-'SCRIPT' \
	sed -f - -i /etc/apache2/ports.conf
		/^Listen/s/[[:digit:]]*$/8001/
	SCRIPT

	sed -f - -i /etc/apache2/sites-available/000-default.conf <<-'SCRIPT'
		/VirtualHost/s/:[[:digit:]]*/:8001/
	SCRIPT

	# replace or append in apache env
	<<-'SCRIPT' \
	sed -f - -i /etc/apache2/envvars
		/^APACHE_STARTED_BY_SYSTEMD/s/=.*/=false/
		t
		$aexport APACHE_STARTED_BY_SYSTEMD=false
	SCRIPT

	# cgi
	bash -esx 7 <&6

SETUP
	# apt 
	update-alternatives --set editor /usr/bin/vim.tiny

	wget --continue \
		https://pkgmaster.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb

	dpkg --install devuan-keyring* > /dev/null

	cat > /etc/apt/sources.list <&4

	apt-get --quiet update

	# vim
	cat > ~/.vimrc <<-'VIMRC'
		source $VIMRUNTIME/defaults.vim
		set background=light
		set paste
	VIMRC

	# set runlevel with runit-init
	apt-get install --yes --quiet apt
	apt-get purge --yes --quiet --allow-remove-essential sysvinit-core
	apt-get install --yes --quiet runit-init
	update-alternatives --install /sbin/systemctl update-rc /bin/true 50

	# Setting up lxcfs (3.0.3-2) ...
	# sed: can't read /etc/mtab: No such file or directory
	# invoke-rc.d: initscript lxcfs, action "start" failed.
	# https://www.debian.org/releases/wheezy/i386/release-notes/ch-information.en.html
	invoke-rc.d checkroot.sh start

	# install
	DEBIAN_FRONTEND=noninteractive \
	xargs apt-get install --yes --quiet <&5 \
	# --target-release=t \
	# --option=APT::Default-Release=ascii
	find /etc/init.d/{smbd,nmbd,vsftpd,cron,apache2,atd} -type f |
	xargs -I@ sh @ stop

APTINSTALL
	#deb ftp://localhost/debian ascii main
	#deb http://deb.devuan.org/merged beowulf main
	#deb http://deb.devuan.org/merged ceres main
	#deb http://pkgmaster.devuan.org/merged ascii main
	#deb http://pkgmaster.devuan.org/merged testing main
	#deb-src ftp://localhost/debian ascii main
	#deb-src http://deb.devuan.org/merged beowulf main
	#deb-src http://deb.devuan.org/merged ceres main
	#deb-src http://pkgmaster.devuan.org/merged ascii main
	#deb-src http://pkgmaster.devuan.org/merged testing main
	#deb-src http://pkgmaster.devuan.org/merged unstable main
	#deb http://pkgmaster.devuan.org/merged stable main contrib
	#deb http://pkgmaster.devuan.org/merged testing main
	deb [arch=i386] http://pkgmaster.devuan.org/merged jessie main contrib
	deb [arch=i386] http://pkgmaster.devuan.org/merged ascii main contrib
	deb [arch=i386] http://pkgmaster.devuan.org/merged beowulf main contrib
APTSOURCES
	alsa-utils
	apache2
	apt-utils
	at
	binutils
	btrfs-progs
	busybox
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
	gcc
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
	samba
	schroot
	screen
	shellinabox
	strace
	tmux
	u-boot-tools
	util-linux
	usbutils
	vifm
	vim-nox
	vsftpd
	wavemon
	wget
	zsh
PACKAGES
	#!/bin/sh

	# shellinabox user
	[ -d /var/lib/shellinabox ] || {
	mkdir /var/lib/shellinabox
	chown shellinabox:shellinabox /var/lib/shellinabox

	[ -r /etc/letsencrypt/live/$(hostname)/privkey.pem ] &&
	[ -r /etc/letsencrypt/live/$(hostname)/fullchain.pem ] &&
	cat \
	/etc/letsencrypt/live/$(hostname)/privkey.pem \
	/etc/letsencrypt/live/$(hostname)/fullchain.pem \
	> /var/lib/shellinabox/certificate-$(hostname).pem
	}

 # serve-cgi-bin enabled by default
	: cat > /etc/apache2/conf-available/shellinabox.conf  \
	<<-'HTTPD'
		<Directory "/usr/lib/cgi-bin">
		Options ExecCGI
		SetHandler cgi-script
		</Directory>
	HTTPD

	# read basename $REPLY from stdin
	while read <&$1
	do
	0<<-'BASH' \
	6<<-'SERVICE' \
	5<<-'SEDSCRIPT' \
	bash -sex $(printf %q $(basename $REPLY))
		test -d /var/www/html/$1 || {
		mkdir /var/www/html/$1
		sed -f <(xargs <&5 -0 -I@ printf @ $1) <&6 \
		> /usr/lib/cgi-bin/$1
		chown www-data /usr/lib/cgi-bin/$1
		chmod +x /usr/lib/cgi-bin/$1
		}
	BASH
		#!/bin/sh
		shellinaboxd --cgi \
		--disable-ssl \
		--cert=/var/lib/shellinabox \
		--service=/:www-data:www-data:/var/www/html:top \
	SERVICE
		/--service/s^=.*^=/:www-data:www-data:/var/www/html/scriptreplay/%s:scriptreplay\\\\\ -ttimingfile\\\\\ typescript\\\\\ 10^
	SEDSCRIPT
	done
CGIBIN

#!/bin/sh
TERM=linux schroot -- bash -e -l -i -x -o vi <<-"EOT"
	update-alternatives --set editor /usr/bin/vim.tiny
	: <<-'SKIP'
	wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
	dpkg -i devuan-keyring*

	wget -q -O - \
		https://pkg.jenkins.io/debian/jenkins.io.key |
	apt-key add -

	cat > /etc/apt/sources.list <<-EOF
		deb http://pkg.jenkins.io/debian binary/
		deb http://deb.devuan.org/merged ascii main
		deb-src http://deb.devuan.org/merged ascii main
		#deb http://deb.devuan.org/merged beowulf main
		#deb-src http://deb.devuan.org/merged beowulf main
		#deb http://deb.devuan.org/merged ceres main
		#deb-src http://deb.devuan.org/merged ceres main
	EOF
	SKIP

	apt-get update
	
	apt install --yes supermin kvmtool
	DEBIAN_FRONTEND=noninteractive apt install --option='APT::Get::Download-Only=false' --quiet --assume-yes bash man mount busybox strace ncurses-term ncurses-bin samba smbclient cifs-utils smbldap-tools ldap-utils udhcpc jenkins default-jre stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils

		supermin --verbose --prepare --use-installed -o supermin.d busybox mount bash udhcpc strace samba file bsdutils mailutils coreutils tzdata ncurses-bin ncurses-term eudev net-tools hostname elogind smbclient jenkins default-jre stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils
	
	bash -ex <<-'BASH'
		cat > init <<EOF
			#!/bin/bash
			hostname samba

			# users and groups
			touch /etc/shadow
			groupadd --gid=0 root
			useradd --gid=0 --uid=0 --base-dir=/ --shell=/bin/bash root
			useradd nobody
			useradd jenkins --create-home
			chown -R jenkins /var/{cache,lib,log}/jenkins
			pam-auth-update --package --force

			# http://www.tldp.org/LDP/lfs/LFS-BOOK-6.1.1-HTML/chapter06/devices.html
			mknod -m 600 /dev/console c 5 1
			#mknod -m 666 /dev/null c 1 3
			mknod -m 666 /dev/ptmx c 5 2
			mknod -m 666 /dev/random c 1 8
			mknod -m 666 /dev/tty c 5 0
			mknod -m 666 /dev/urandom c 1 9
			mknod -m 666 /dev/zero c 1 5
			chmod 666 /dev/null /dev/zero
			#chown root:root /dev/null /dev/zero
			chown root:root /dev/random /dev/urandom

			mkdir -v /dev/pts
			mkdir -v /dev/shm
			mount -vt devpts -o gid=4,mode=620 none /dev/pts
			mount -vt tmpfs none /dev/shm
			mount -vt proc /proc /proc
			mount -vt sysfs /sys /sys

			busybox --install -s
			stow --dir=/usr/lib/jvm/default-java --target=/usr/bin bin

			# lo
			ifconfig lo 127.0.0.1
			ifconfig eth0 up
			udhcpc eth0
			ln -sf /usr/share/zoneinfo/UTC /etc/localtime

			cp /usr/share/samba/smb.conf /etc/samba/smb.conf -av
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

			#/etc/init.d/samba start
			#/etc/init.d/jenkins start
			echo Welcome to supermin!
			exec sulogin --force
		EOF
		
		chmod +x init
		tar zcf supermin.d/init.tar.gz ./init

		supermin --verbose --build supermin.d -f ext2 -o appliance.d
	BASH
EOT

exec lkvm run -n -k appliance.d/kernel -i appliance.d/initrd -d appliance.d/root -p 'root=/dev/vda'


: /bin/su -l jenkins --shell=/bin/bash -c '/usr/bin/daemon --name=jenkins --inherit --env=JENKINS_HOME=/var/lib/jenkins --output=/var/log/jenkins/jenkins.log --pidfile=/var/run/jenkins/jenkins.pid -- /bin/java -Djava.awt.headless=true -jar /usr/share/jenkins/jenkins.war --webroot=/var/cache/jenkins/war --httpPort=8080'

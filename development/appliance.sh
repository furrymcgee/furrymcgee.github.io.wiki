#!/bin/sh
update-alternatives --set editor /usr/bin/vim.tiny
: <<-'SKIP'
SKIP
wget -c http://deb.devuan.org/devuan/pool/main/d/devuan-keyring/devuan-keyring_2017.10.03_all.deb
dpkg --install devuan-keyring*

wget --no-check-certificate --output-document=- \
	https://pkg.jenkins.io/debian/jenkins.io.key |
apt-key add -

cat > /etc/apt/sources.list <<-EOF
	deb http://pkg.jenkins.io/debian binary/
	deb http://deb.devuan.org/merged testing main
	deb-src http://deb.devuan.org/merged testing main
	deb http://deb.devuan.org/merged ascii main
	deb-src http://deb.devuan.org/merged ascii main
	#deb http://deb.devuan.org/merged beowulf main
	#deb-src http://deb.devuan.org/merged beowulf main
	#deb http://deb.devuan.org/merged ceres main
	#deb-src http://deb.devuan.org/merged ceres main
EOF

apt-get update
apt install --yes supermin kvmtool
DEBIAN_FRONTEND=noninteractive apt install --option='APT::Get::Download-Only=false' --quiet --assume-yes bash dash man mount busybox strace ncurses-term ncurses-bin samba smbclient cifs-utils smbldap-tools ldap-utils udhcpc default-jre stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils jenkins vsftpd

supermin --verbose --prepare --use-installed -o supermin.d busybox mount bash dash udhcpc strace samba file bsdutils mailutils coreutils tzdata ncurses-bin ncurses-term eudev net-tools hostname elogind smbclient jenkins default-jre stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils vsftpd

<&3 cat > init

chmod +x init
tar zcf supermin.d/init.tar.gz ./init

supermin --verbose --build supermin.d -f ext2 -o appliance.d

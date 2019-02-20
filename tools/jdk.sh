#!/bin/bash
# Create the appliance in a schroot and
# configures the shellinabox daemon.
# Process edits variable SHELLINABOX_ARGS which
# will be evaluated by the daemon at runtime.
# File descriptors sorted in reverse order

echo Create Jenkins

cat > /etc/apt/sources.list.d/jenkins-ci.list <<-'CAT'
	deb http://pkg.jenkins-ci.org/debian binary/ 
CAT

wget --no-check-certificate --output-document=- \
	https://pkg.jenkins.io/debian/jenkins.io.key |
apt-key add -

apt update

apt install --yes supermin kvmtool shellinabox || exit 1

DEBIAN_FRONTEND=noninteractive apt install \
	--quiet \
	--assume-yes \
	--option='Acquire::http::AllowRedirect=true' \
	--option='APT::Get::Download-Only=false' \
	at bash dash man mount base-files busybox strace ncurses-term ncurses-bin samba smbclient cifs-utils smbldap-tools ldap-utils udhcpc stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils vsftpd sed haveged default-jre || exit 1

	apt --yes install jenkins=2.156 || {
		sed -i /etc/init.d/jenkins \
			-e /JAVA_ALLOWED_VERSION/s/\"18\"/\"110\ 2019-01-15\"/

		sed -i /etc/default/jenkins -f - <<-'SED'
			/enable-future-java/b
			/^JENKINS_ARGS/s/"\(.*\)"/"\1 --enable-future-java"/
		SED
	} && 
	apt --yes install jenkins=2.156

supermin --verbose --prepare --use-installed -o supermin.d at busybox mount bash dash udhcpc strace samba file base-files bsdutils mailutils coreutils tzdata ncurses-bin ncurses-term eudev net-tools hostname elogind smbclient stow sysvinit-utils util-linux login libc-bin libpam-runtime libpam0g apache2-utils vsftpd sed haveged jenkins default-jre || exit 1



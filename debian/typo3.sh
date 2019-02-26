#!/bin/sh
# Run debootstrap and build schroot create typo3 website in chroot
# sudo TERM=linux schroot -d/root -- bash -ex < debian/typo.sh

# Setup
# Configuration in /etc/php/7.3/apache2/php.ini
# Create FIRST_INSTALL in www root
exec bash -ex \
3<&0 \
6<debian/debootstrap.sh \
7<debian/apache.sh \
8<tools/typo3.sh \
9<<-'SULOGIN' \
0<<-'DEBOOTSTRAP' \
5<<-'CGI-BIN'
	a2enmod cgid
	a2enconf serve-cgi-bin
	service vsftpd start
	service apache2 start
	exec sulogin --login-shell --timeout 3 <&3
SULOGIN
	# create schroot
	schroot -d/root -- true &> /dev/null || 
	bash -x <&6

	# install packages
	schroot -d/root <&7 -- bash -s 5

	# install busybox
	schroot -d/root <&8

	# start
	exec schroot -d/root <&9

DEBOOTSTRAP
	typo3
CGI-BIN

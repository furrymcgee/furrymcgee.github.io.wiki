#!/bin/sh
# Run debootstrap and build schroot
# sudo TERM=linux schroot -d/root -- bash -ex < cdimage.sh
3<&0 \
6<debian/debootstrap.sh \
7<debian/apache.sh \
8<tools/busybox.sh \
9<<-'SULOGIN' \
0<<-'DEBOOTSTRAP' \
5<<-'CGI-BIN' \
exec bash -ex 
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
	schroot -d/root <&7 -- bash -exs 5

	schroot --all-sessions --end-session || exit 2

	# install supermin
	schroot -v -d/root <&8 || exit 5

	# start
	exec schroot -d/root <&9

DEBOOTSTRAP
	supermin
CGI-BIN

#!/bin/sh
# Run debootstrap and build schroot
# sudo TERM=linux schroot -d/root -- bash -ex < cdimage.sh
# cat /etc/letsencrypt/live/lippydanger.jumpingcrab.com/{privkey,fullchain}.pem |
# tee /var/lib/shellinaboxd/certificate{,-lippydanger.jumpingcrab.com}.pem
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
	schroot -d/root <&7 -- bash -s 5

	# install busybox
	: schroot -d/root <&8

	# start
	exec schroot -d/root <&9

	# create cdimage
	: bash -x <&5
DEBOOTSTRAP
	shellinabox
CGI-BIN

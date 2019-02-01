#!/bin/sh
# https://git.devuan.org/devuan/devuan-sdk
# sudo TERM=linux schroot -d/root -- bash -ex < postgres.sh
# aborting: unknown group 'cockpit-ws' in statoverride file
# dpkg-reconfigure cockpit-ws 

3<&0 \
6<debian/debootstrap.sh \
7<debian/apache.sh \
8<databases/postgresql.sh \
9<<-'SULOGIN' \
0<<-'DEBOOTSTRAP' \
5<<-'CGI-BIN' \
exec bash -ex 
	a2enmod cgid
	a2enconf serve-cgi-bin
	service apache2 start
	exec sulogin --login-shell --timeout 3 <&3
SULOGIN
	# create schroot
	schroot -d/root -- true &> /dev/null || 
	bash -x <&6

	# install packages
	schroot -d/root <&7 -- bash -s 5

	# create application
	schroot -d/root <&8

	# start
	exec schroot -d/root <&9

DEBOOTSTRAP
	postgres
CGI-BIN

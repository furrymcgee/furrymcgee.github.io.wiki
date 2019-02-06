#!/bin/sh
# https://git.devuan.org/devuan/devuan-sdk
# sudo TERM=linux schroot -d/root -- bash -ex < postgres.sh

3<&0 \
6<debian/debootstrap.sh \
7<debian/apache.sh \
9<<-'SULOGIN' \
0<<-'DEBOOTSTRAP' \
5<<-'CGI-BIN' \
8<<-'JITSI' \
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
	# See https://jitsi.org/downloads
	# First install the Jitsi repository key onto your system:
	wget -qO - https://download.jitsi.org/jitsi-key.gpg.key |
	apt-key add -

	#Create a sources.list.d file with the repository:
	cat > /etc/apt/sources.list.d/jitsi-stable.list <<-'APT'
		deb https://download.jitsi.org stable/
	APT

	# Update your package list:
	apt-get --yes update
	# Install the full suite:
	apt-get --yes install jitsi-meet
	# or only the packages you need like for example:
	: apt-get --yes install jitsi-videobridge jicofo jigasi
JITSI

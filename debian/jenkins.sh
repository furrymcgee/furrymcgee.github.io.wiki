#!/bin/sh
# Run debootstrap and build schroot
# sudo TERM=linux schroot -d/root -- bash -ex < cdimage.sh
exec bash -ex 
3<&0 \
4<<-'LKVM' \
5<<-'CGI-BIN' \
6<debian/debootstrap.sh \
7<debian/apache.sh \
8<tools/busybox.sh \
9<<-'APT' \
0<<-'DEBOOTSTRAP' \

	service atd start
	at NOW+3min <<<killall\ lkvm
	exec lkvm run -k appliance.d/kernel -i appliance.d/initrd -d appliance.d/root  -p root=/dev/vda
LKVM
	jenkins
CGI-BIN
	cat > /etc/apt/sources.list.d/jenkins-ci.list <<-'CAT'
		deb http://pkg.jenkins-ci.org/debian binary/ 
	CAT

	wget --no-check-certificate --output-document=- \
		https://pkg.jenkins.io/debian/jenkins.io.key |
	apt-key add -
APT

	# create schroot
	schroot -d/root -- true &> /dev/null || 
	bash -x <&6

	# install packages
	schroot -d/root <&7 -- bash -s 5

	# install supermin
	: cat > /etc/init.d/rcS <<-'RUN'
		DEBIAN_FRONTEND=noninteractive \
		pam-auth-update --package --force

		/bin/su -l jenkins --shell=/bin/bash -c '/bin/java -Djava.awt.headless=true -jar /usr/share/jenkins/jenkins.war --webroot=/var/cache/jenkins/war --httpPort=8080 --enable-future-java'
	RUN

	schroot -d/root <&8

	# start
	exec schroot -d/root <&9

DEBOOTSTRAP

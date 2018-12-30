#!/bin/sh
# Run debootstrap and build schroot
# sudo TERM=linux schroot -d/root -- bash -ex < cdimage.sh
3<&0 \
6<debian/debootstrap.sh \
7<debian/apache.sh \
8<tools/busybox.sh \
9<<-'JENKINS' \
0<<-'DEBOOTSTRAP' \
5<<-'CGI-BIN' \
exec bash -ex 
	service atd start
	at NOW+3min <<<killall\ lkvm
	exec lkvm run -k appliance.d/kernel -i appliance.d/initrd -d appliance.d/root  -p root=/dev/vda
JENKINS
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
	jenkins
CGI-BIN

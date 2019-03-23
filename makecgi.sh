#!/bin/sh
# argument $1 selects the application
# example: time sudo TMPDIR=/mnt/disk/tmp bash -x makecgi.sh postgres
0<<-'APPLICATION' \
grep $1 |
	shellinabox
	supermin
	cdimage
	jenkins
	jitsi
	typo3
	postgres
	android
APPLICATION
while read REPLY
do
	[ -d debian ] || exit 1
	[ -d ../scriptreplay/$1 ] || mkdir ../scriptreplay/$1 || exit 2

	< /dev/null script \
		--return \
		--command=bash\ -ex\ debian/$1.sh \
		--timing=../scriptreplay/$1/timingfile \
		../scriptreplay/$(/usr/bin/printf %q $REPLY)/typescript || exit 3

	schroot -d/root -- tar cC /usr/lib cgi-bin |
	tar vx
done 

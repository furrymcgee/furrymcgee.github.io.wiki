#!/bin/sh
# argument $1 selects the application
# example: time sudo TMPDIR=/mnt/disk/tmp bash -x makecgi.sh jenkins
0<<-'APPLICATION' \
grep $1 |
	shellinabox
	supermin
	cdimage
	jenkins
	jitsi
	typo3
	postgres
APPLICATION
while read REPLY
do
	[ -d debian ] || exit 1
	[ -d ../scriptreplay/$1 ] || mkdir ../scriptreplay/$1 || exit 2

	< /dev/null script \
		--return \
		--command=bash\ -x\ debian/$1.sh \
		--timing=../scriptreplay/$1/timingfile \
		../scriptreplay/$(printf %q $REPLY)/typescript

	tar c --files-from=- <<-FILES |
		../scriptreplay/$1/typescript
		../scriptreplay/$1/timingfile
	FILES
	schroot -d/root -- tar vx --directory=/var/www/html

	schroot -d/root -- tar cC /usr/lib cgi-bin |
	tar vx
done 

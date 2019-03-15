#!/bin/make -f -
# execute jenkins and cdimage build scripts and
# create a cgi-bin for shellinabox replay

# make cgi-bin/jenkins cgi-bin/cdimage
cgi-bin/%: makecgi.sh
	sh -x $^ $$(basename $@)

../scriptreplay/postgres/typescript:
	#TMPDIR=/mnt/disk/tmp
	bash -x makecgi.sh postgres

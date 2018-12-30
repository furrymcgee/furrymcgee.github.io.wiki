#!/bin/bash

# external files
exec 20<packages 

# download packages and create ftparchive
12<<-'APTSOURCES' \
11<<-'APTRELEASE' \
10<<-'APTSECURITY' \
9<<-'APTDOWNLOAD' \
8<<-'PACKAGES' \
7<<-'SCAN' \
6<<-'GPG' \
5<<-'SIGN' \
0<<-'SCHROOT' \
schroot --directory=/root -- bash || exit 2
	deb [trusted=yes] http://deb.devuan.org/merged testing main
	deb-src [trusted=yes] http://deb.devuan.org/merged testing main
	deb [trusted=yes] http://deb.devuan.org/devuan unstable main
	deb-src [trusted=yes] http://deb.devuan.org/devuan unstable main
APTSOURCES

	APT::Default-Release "unstable";
APTRELEASE

	# disable some protection by default and ensure we still do the verification
	# correctly
	Acquire::AllowInsecureRepositories "1";
	Acquire::AllowDowngradeToInsecureRepositories "1";
APTSECURITY

	# install tools
	cat > /etc/apt/sources.list <&12
	cat > /etc/apt/apt.conf.d/default-release <&11
	cat > /etc/apt/apt.conf.d/weaken-security <&10

	apt-get update
	: apt-get -o'Acquire::AllowInsecureRepositories="yes";' update
	apt-get install --yes dpkg-dev fuseiso
	: apt-get install --yes fdisk/testing mount/testing sysvinit-utils/testing util-linux/testing bsdutils/testing libblkid1/testing libfdisk1/testing libmount1/testing libsmartcols1/testing libuuid1/testing

	# download release
	wget --continue --no-check-certificate --directory-prefix=/tmp \
		ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso \
		#https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso

	# apt-get download required packages
	mkdir work debian{,/doc,/pool} &&
	touch debian/doc/README 

	: fuseiso -p /tmp/de*.iso iso
	: mount overlay debian/pool \
		-t overlay \
		-o lowerdir=iso/debian/pool \
		-o upperdir=debian/pool \
		-o workdir=work
APTDOWNLOAD
	
	grep ^Package\\\|^Priority\\\|^Filename |
	paste - - - |
	sort |
	nl -n ln |
	tee >(
		# join required and important packages
		sort -k5 |
		join -15 - <(
			cat <<<$'important\nrequired'
		) |
		cut -d\  -f4,7 |
		nl -n ln |
		join -j5 <(seq 1) -
	) > >(
		# join desired packages
		sort -k3 | 
		join -13 - <(
			# append packages and dependencies
			tee <&20 >(
				xargs apt-cache depends \
					--recurse \
					--installed \
					--no-pre-depends \
					--no-suggests \
					--no-recommends \
					--no-conflicts \
					--no-breaks \
					--no-replaces \
					--no-enhances |
				grep Depends: |
				cut -d: -f2 |
				cut -d\  -f2 |
				grep -v '^<'
			) | sort | uniq
		) |
		cut -d\  -f1,7 |
		sort -n -k2 |
		nl -n ln |
		join -j5 <(seq 2 2) -
	) |
	cut -d\  -f4,5 |
	sort | uniq |

	# format input for shell reuse
	grep -o \\S* |
	xargs -I@ printf %q\\n '@' |
	sed -e 1~2s/^/basename\ /e -e 0~2s/^/dirname\ /e |
	xargs -I@ printf %q\\n '@' |

	# divide package list into directories
	paste - - |
	nl -n ln |
	tee >(
		# package names
		cut -f1,2 | join <(seq 2 2) - -j3
	) > >(
		# uniq directory names
		cut -f1,3 | join <(seq 1) - -j3 | uniq -i2
	) |
	sort -k2 -n | 
	cut -d\  -f2,4 |

	# group packages by folders in one line
	sed /^1\ /i\\\\\x00 |
	tail -z -n+2 |
	cut -d\  -f2 |
	tr \\n\\\000 \\\ \\\n |

	# print apt commands
	sed -f<(cat <<-'SED'
		s/^\s*\([[:graph:]]*\)\s*\(.*\)$/\
		mkdir -p \1 \&\& cd \1 \&\& apt-get download \2/
	SED
	)
PACKAGES

	while read; do
		mkdir -p debian/dists/testing/main/$REPLY
		tee debian/dists/testing/main/$REPLY/Release <<-EOF
			Archive: testing
			Origin: Devuan
			Label: testing
			Version: 2.0.0
			Component: main
			Architecture: amd64
	EOF
	done <<-WHILE
		binary-amd64
		source
	WHILE

	dpkg-scanpackages debian/pool |
	tee debian/dists/testing/main/binary-amd64/Packages | 
	tee >(
		xz -z > debian/dists/testing/main/binary-amd64/Packages.xz
	) | grep ^Package: | sort

	dpkg-scansources debian/pool |
	tee debian/dists/testing/main/source/Sources | 
	xz -z \
	> debian/dists/testing/main/source/Sources.xz

	apt-ftparchive release debian/dists/testing \
		-o APT::FTPArchive::Release::Origin="Debian" \
		-o APT::FTPArchive::Release::Label="Debian" \
		-o APT::FTPArchive::Release::Suite="testing" \
		-o APT::FTPArchive::Release::Codename="testing" \
		-o APT::FTPArchive::Release::Valid-Until="$(date --rfc-2822 --utc --date=@1600000000)" \
		-o APT::FTPArchive::Release::Architectures="amd64 source" \
		-o APT::FTPArchive::Release::Components="main" \
		-o APT::FTPArchive::Release::Description="Description: Experimental packages - not released use at your own risk." \
	> debian/dists/testing/Release
SCAN

	# Sign files
	gpg --yes -abs -o dists/sid/Release.gpg dists/sid/Release
	gpg --clearsign -o dists/sid/InRelease dists/sid/Release

	# import signatures on client
	gpg --recv-key --keyserver localhost 0123456789ABCDEF
	gpg --list-sigs
	gpg --export 0123456789ABCDEF > /usr/share/keyrings/archive-keyring.gpg

GPG
	deb [trusted=yes signed-by=/usr/share/keyrings/archive-keyring.gpg] ftp://localhost/debian sid main
	deb-src [trusted=yes signed-by=/usr/share/keyrings/archive-keyring.gpg] ftp://localhost/debian sid main

	#deb file:/var/www/html/packages/amd64/ /
	#deb-src file:/var/www/html/packages/amd64/ /
	#deb [signed-by=/usr/share/keyrings/archive-keyring.gpg] file:/srv/reprepro/debian /
	#deb-src [signed-by=/usr/share/keyrings/archive-keyring.gpg] file:/srv/reprepro/debian /
SIGN

	# apt download
	[ -d debian ] || {
		bash -x <&10

		# read packages with filename
		< /var/lib/apt/lists/deb.devuan.org_merged_dists_testing_main_binary-amd64_Packages \
		bash -e <(cat <&8) |

		# execute parallel apt-get
		xargs --replace=@ --max-procs=$(nproc) sh -c '@'

		# rename packages with epochs version
		find -name '*%*' -exec dpkg-name -o {} +
	}

	# debian sources
	[ -d pool/main/d ] || {
		mkdir pool/main
		mkdir pool/main/d
		bash -e <<-'BASH'
			cd pool/main/d
			xargs apt-get source --download-only <<-DEBSRC
				debian-installer
				debootstrap
				devuan-baseconf
				devuan-keyring
			DEBSRC
		BASH

		# debian installer
		: wget --continue \
			http://deb.devuan.org/devuan/pool/main/d/debian-installer/debian-installer_20180717+devuan1{.dsc,.tar.gz,_amd64.deb}
		: xargs -L1 wget -c -r -l6 -nv -nc -np -nH --cut-dirs=3 -P \
			debian/dists/ascii <<-DI
			http://deb.devuan.org/devuan/dists/ascii/main/debian-installer/binary-amd64/
			http://deb.devuan.org/devuan/dists/ascii/main/installer-amd64/current/images/
		DI
	}

	# scan packages
	bash -ex <&7

	# sign repository
	: bash -ex <&6

	: cat >> /etc/apt/sources.list  <&5

	# cleanup
	: umount debian/pool
	: umount iso

	# scan packages
	: fuseiso -p /tmp/de*.iso iso
	: mount overlay debian/pool \
		-t overlay \
		-o lowerdir=iso/debian/pool \
		-o upperdir=debian/pool \
		-o workdir=work

	: umount debian/pool
	: umount iso
SCHROOT

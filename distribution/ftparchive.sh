#!/bin/bash
# debian ftp archive

# install tools
cat > /etc/apt/sources.list <<-EOF
	deb http://deb.devuan.org/merged testing main
	deb-src http://deb.devuan.org/merged testing main
	#deb http://deb.devuan.org/devuan sid main
	#deb-src http://deb.devuan.org/devuan sid main
EOF
: cat > /etc/apt/apt.conf.d/default-release <<-EOF
	APT::Default-Release "testing";
EOF

apt-get update
apt-get install --yes dpkg-dev fuseiso
: apt-get install --yes --allow-downgrades fdisk/testing mount/testing sysvinit-utils/testing util-linux/testing bsdutils/testing libblkid1/testing libfdisk1/testing libmount1/testing libsmartcols1/testing libuuid1/testing


# download release
wget --continue --no-check-certificate --directory-prefix=/tmp \
	ftp://ftp.nluug.nl/pub/os/Linux/distr/devuan/devuan_ascii/installer-iso/devuan_ascii_2.0.0_amd64_cd-1.iso \
	#https://cdimage.debian.org/cdimage/weekly-builds/amd64/iso-cd/debian-testing-amd64-netinst.iso

# apt-get download required packages

[[ -d debian ]] ||
mkdir work debian{,/doc,/pool} &&
touch debian/doc/README 

: fuseiso -p /tmp/de*.iso iso
: mount overlay debian/pool \
	-t overlay \
	-o lowerdir=iso/debian/pool \
	-o upperdir=debian/pool \
	-o workdir=work

cd debian || exit 1
bash -e <<-'EOF'
	# read packages with filename
	< /var/lib/apt/lists/deb.devuan.org_merged_dists_testing_main_binary-amd64_Packages \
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
			<&3 tee >(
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
	) |

	# execute parallel apt-get
	xargs --replace=@ --max-procs=$(nproc) sh -c '@'
	
	# rename packages with epochs version
	find -name '*%*' -exec dpkg-name -o {} +

	# transition
	# find -name libcomerr2_1.43.4-2_amd64.deb -delete

	#cat && exit 1

	mkdir -p pool/main/d
	bash -e <<-'BASH'
		cd pool/main/d
		xargs apt-get source --download-only <<-XARGS
			debian-installer
			debian-keyring
			debootstrap
			devuan-baseconf
			devuan-keyring
		XARGS
	BASH

	# download debian installer in debian/dists
	: wget --continue \
		http://deb.devuan.org/devuan/pool/main/d/debian-installer/debian-installer_20180717+devuan1{.dsc,.tar.gz,_amd64.deb}
	: xargs -L1 wget -c -r -l6 -nv -nc -np -nH --cut-dirs=3 -P \
		debian/dists/ascii <<-DI
		http://deb.devuan.org/devuan/dists/ascii/main/debian-installer/binary-amd64/
		http://deb.devuan.org/devuan/dists/ascii/main/installer-amd64/current/images/
	DI
EOF

# cleanup
cd -
: umount debian/pool
: umount iso

# scan packages
: fuseiso -p /tmp/de*.iso iso
: mount overlay debian/pool \
	-t overlay \
	-o lowerdir=iso/debian/pool \
	-o upperdir=debian/pool \
	-o workdir=work
bash -ex <<-'SCAN'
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
	tee >(
		xz -z > \
			debian/dists/testing/main/source/Sources.xz
	)

	apt-ftparchive release debian/dists/testing \
		-o APT::FTPArchive::Release::Origin="Debian" \
		-o APT::FTPArchive::Release::Label="Debian" \
		-o APT::FTPArchive::Release::Suite="testing" \
		-o APT::FTPArchive::Release::Codename="testing" \
		-o APT::FTPArchive::Release::Valid-Until="$(date --rfc-2822 --utc --date=@1600000000)" \
		-o APT::FTPArchive::Release::Architectures="amd64 source" \
		-o APT::FTPArchive::Release::Components="main" \
		-o APT::FTPArchive::Release::Description="Description: Experimental packages - not released use at your own risk." \
	| tee \
		debian/dists/testing/Release
	
SCAN

: umount debian/pool
: umount iso
pwd

: <<-'GPG'
	# Sign files
	gpg --yes -abs -o dists/sid/Release.gpg dists/sid/Release
	gpg --clearsign -o dists/sid/InRelease dists/sid/Release

	# import signatures on client
	gpg --recv-key --keyserver localhost 0123456789ABCDEF
	gpg --list-sigs
	gpg --export 0123456789ABCDEF > /usr/share/keyrings/archive-keyring.gpg

	cat >> /etc/apt/sources.list <<APT
		deb [signed-by=/usr/share/keyrings/archive-keyring.gpg] ftp://localhost/debian sid main
		deb-src [signed-by=/usr/share/keyrings/archive-keyring.gpg] ftp://localhost/debian sid main

		#deb file:/var/www/html/packages/amd64/ /
		#deb-src file:/var/www/html/packages/amd64/ /

		#deb [signed-by=/usr/share/keyrings/archive-keyring.gpg] file:/srv/reprepro/debian /
		#deb-src [signed-by=/usr/share/keyrings/archive-keyring.gpg] file:/srv/reprepro/debian /
	APT
GPG

: <<SKIP
# disable some protection by default and ensure we still do the verification
# correctly
cat > /etc/apt/apt.conf.d/weaken-security <<EOF
Acquire::AllowInsecureRepositories "1";
Acquire::AllowDowngradeToInsecureRepositories "1";
EOF
apt-get -o'Acquire::AllowInsecureRepositories="yes";' update
SKIP


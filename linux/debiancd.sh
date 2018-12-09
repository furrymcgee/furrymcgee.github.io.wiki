#!/bin/sh

# see ftparchive.sh
cd /srv/mirror || exit 1

apt-get install --yes debian-cd

cd /usr/share/debian-cd || exit 2

# check packages required in mirror
while read
	do
		: tools/which_deb $OLDPWD/debian sid $REPLY binary || exit 2
	done <<-EOF
	coreutils
	debian-archive-keyring
	debian-installer
	debootstrap
	installation-guide-amd64
	isolinux
	syslinux-common
	tasksel-data
EOF

# tools/which_deb $OLDPWD/debian sid debootstrap || exit 3

# debootstrap --no-check-gpg --arch $(dpkg-architecture -qDEB_HOST_ARCH) --print-debs sid $OLDPWD/tmp/debootstrap.tmp file:$OLDPWD/debian | tr ' ' '\n' | tee $BDIR/debootstrap-list
          
# BASEDIR=$PWD MIRROR=$OLDPWD/debian ARCHES=$(dpkg-architecture -qDEB_HOST_ARCH) TDIR=$OLDPWD/tmp CODENAME=sid DISKTYPE=CD OUT=$OLDPWD/debian-cd-test make ok || exit 4

# mkdir -p $OLDPWD/tmp/sid && BASEDIR=$PWD tools/grab_md5 $OLDPWD/debian $(dpkg-architecture -qDEB_HOST_ARCH) sid sid $OLDPWD/tmp/sid/md5-check || exit 5
 

sed -i Makefile \
	-e '/DEBOOTSTRAP_SCRIPT/s/\s*2>\/dev\/null\s*/ /' \
	-e /INC_SOURCE/s/^\\tif/\\t\\$\(Q\)if/ \
	-e s/^correctstatus:/in\&/ \
	-e /\$\(MAKE\)\ correctstatus\;/s/\;/\ \|\|\ exit\ 1\;/ \
	-e /^\\\$\(ADIR\)\\\/status:/s/status/fake\&/ \


	#-e /^apt=/s/=\\\$/=bash\ \\\$/ \

sed -i CONF.sh \
	-e /^export\ CONTRIB=1/s/^/\#/ \
	-e /^export\ CODENAME=stretch/s/stretch/sid/ \
	-e /^\#export\ OMIT_DOC_TOOLS=1/s/^\#// \
	-e /^export\ DISKTYPE/s/CD/NETINST/ \

: \
	-e /^export\ INSTALLER_CD/s/^/\#/ \
	-e /^export\ TASK/s/^/\#/ \
	-e /^\#export\ INSTALLER_CD/s/^\#// \
	-e /^\#export\ TASK/s/^\#// \
	-e /^export\ INSTALLER_CD=/s/^\\\(\.\*=\\\)./\\11/ \
	-e /^export\ TASK=/s/^\\\(\.\*=\\\).\*/\\1debian-installer/ \
	-e /^\#export\ DISC_START_HOOK=/s/^\#// \
	-e /^export\ DISC_START_HOOK=/s/^\\\(\.\*=\\\).*/\\1echo\\\\\ start/ \


sed -i tools/make_disc_trees.pl \
	-e /\$size_check\ \$cddir/d

sed -i tools/apt-selection \
	-e s/\\\.\ CONF\\\.sh/.\ .\\\/CONF.sh/

sed -i tools/generate_di_list \
	-e /Missing\ package/s%file.\*\\\\n%file:\ \$mirror_path/\$component/debian-installer/binary-\$arch/Packages.\{gz,xz\}\\\\n%


exit(){
while read; do
	unset exit && exit $1
	apt-get $REPLY check || apt $REPLY search . && unset exit && exit $1
done <<-'EOF'
	-o Dir::State::status=$OLDPWD/tmp/apt/sid-$(dpkg-architecture -qDEB_HOST_ARCH)/status \
	-o Dir::State=$OLDPWD/tmp/apt/sid-$(dpkg-architecture -qDEB_HOST_ARCH)/apt-state/ \
	-o Dir::Cache=$OLDPWD/tmp/apt/sid-$(dpkg-architecture -qDEB_HOST_ARCH)/apt-cache/ \
	-o Dir::Etc=$OLDPWD/tmp/apt/sid-$(dpkg-architecture -qDEB_HOST_ARCH)/apt/ \
	-o APT::Cache::AllVersions=0 \
	-o APT::Cache::ShowVersion=1 \
	-o APT::Architecture=$(dpkg-architecture -qDEB_HOST_ARCH) \
	-o APT::Architectures::=$(dpkg-architecture -qDEB_HOST_ARCH) \
	-o Acquire::Languages=none \

EOF
}

# https://wiki.debian.org/DebianCustomCD
VERBOSE= VERBOSE_MAKE= bash -ex <<-EOF || exit $?
	source CONF.sh
	make \
		distclean \

	mkdir -p \
		$OLDPWD/tmp/apt/sid-amd64/apt/preferences.d/ \
		$OLDPWD/tmp/apt/sid-amd64/apt/sources.list.d/

	exit 0
	make --debug \
		$OLDPWD/tmp{,/apt/status} \

: ARCH=amd64 tools/apt-selection update || exit 8
: ARCH=amd64 tools/apt-selection check || exit 9
	exit 11


	VERBOSE= BASEDIR=$PWD MIRROR=$OLDPWD/debian TDIR=$OLDPWD/tmp APTTMP=$OLDPWD/tmp/apt CODENAME=sid ARCH=$(dpkg-architecture -qDEB_HOST_ARCH) tools/sort_deps_edu $OLDPWD/tmp/sid/list 

	cpp \
		-nostdinc -P -undef -D ARCH_amd64 -U amd64 -U i386 -U linux -U unix -DFORCENONUSONCD1=0 -I $OLDPWD/tmp/sid/tasks tasks/sid/Debian-generic

	exit 1

	exit 0
EOF



VERBOSE= VERBOSE_MAKE= bash -ex <<-EOF || exit 7
	source CONF.sh

	mkdir $OLDPWD/tmp/sid

	: make --debug \
		mirrorcheck \

	make --debug \
		unstable-map \

	make --debug \
		sid_status \

	exit 0
	make --debug \
		unstable-map init sid_status status \

	exit 0
	make \
		$OLDPWD/tmp/sid/{raw,}list \
		genlist packagelists \

	exit 0
EOF

VERBOSE= VERBOSE_MAKE= bash -ex <<-EOF || exit 7
	source CONF.sh

	exit 0

	make --debug \
		$OLDPWD/tmp/sid/tasks \

	make --debug \
		$OLDPWD/tmp/sid/debootstrap \
	exit 0

	make --debug \
		$OLDPWD/tmp{,/apt/status,/sid{,/tasks,/debootstrap}} \

	make \
		--debug VERBOSE=1 \
		image-trees \

	make \
		images \
		official_images \
	
	: make \
		clean \

	exit 0
EOF

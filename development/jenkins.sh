#!/bin/bash
hostname samba

# users and groups
touch /etc/shadow
groupadd --gid=0 root
groupadd adm
useradd --gid=0 --uid=0 --home-dir=/root --shell=/bin/bash root
useradd nobody
useradd jenkins --create-home
mkdir -p /var/{cache,lib,log}/jenkins
chown -R jenkins /var/{cache,lib,log}/jenkins
pam-auth-update --package --force

# http://www.tldp.org/LDP/lfs/LFS-BOOK-6.1.1-HTML/chapter06/devices.html
mknod -m 600 /dev/console c 5 1
mknod -m 666 /dev/null c 1 3
mknod -m 666 /dev/ptmx c 5 2
mknod -m 666 /dev/random c 1 8
mknod -m 666 /dev/tty c 5 0
mknod -m 666 /dev/urandom c 1 9
mknod -m 666 /dev/zero c 1 5
chmod 666 /dev/null /dev/zero
chown root:root /dev/null /dev/zero
chown root:root /dev/random /dev/urandom

mkdir -v /dev/pts
mkdir -v /dev/shm
mount -vt devpts -o gid=4,mode=620 none /dev/pts
mount -vt tmpfs none /dev/shm
mount -vt proc /proc /proc
mount -vt sysfs /sys /sys

busybox --install -s
stow --dir=/usr/lib/jvm/default-java --target=/usr/bin bin

# lo
ifconfig lo 127.0.0.1
ifconfig eth0 up
udhcpc eth0
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

cp /usr/share/samba/smb.conf /etc/samba/smb.conf -av
cat >> /etc/samba/smb.conf <<'SMB'
[pub]
	comment = Some useful files
	read only = no
	path = /tmp
	guest ok = yes
	browsable = yes
	guest account = nobody
	guest only = yes
SMB

cat > /etc/init.d/rcS <<-'EOF'
	: /etc/init.d/nmbd start
	: /etc/init.d/smbd start
	: /etc/init.d/samba-ad-dc start
	: /etc/init.d/jenkins start
	/etc/init.d/vsftpd start
EOF

sed -i /etc/init.d/jenkins \
	-e /JAVA_ALLOWED_VERSION/s/\"18\"/\"110\ 2018-10-16\"/

sed -i /etc/default/jenkins \
	-e /enable-future-java/b \
	-e /^JENKINS_ARGS/s/\"\\\(.*\\\)\"/\"\\\1\ --enable-future-java\"/

sed -i /etc/vsftpd.conf \
	-e /^anonymous_enable=NO$/s/NO/YES/

chmod +x /etc/init.d/rcS

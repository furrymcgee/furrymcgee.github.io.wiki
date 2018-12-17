# run schroot with ftp server 
schroot --directory=/root -- bash 3<&0 -e <<-EOF
	cat > /etc/apt/sources.list <<-CAT
		#deb [trusted=yes] ftp://localhost/debian testing main
		#deb-src [trusted=yes] ftp://localhost/debian testing main
		deb http://deb.devuan.org/merged testing main
		deb-src http://deb.devuan.org/merged testing main
		deb http://deb.devuan.org/merged unstable main
		deb-src http://deb.devuan.org/merged unstable main
	CAT

	fuseiso -p /tmp/de*.iso iso
	mount overlay /srv/ftp \
		-o ro \
		-t overlay \
		-o lowerdir=iso \
		-o upperdir=debian \
		-o workdir=work \

	sed -i /etc/vsftpd.conf \
		-e /^anonymous_enable=NO$/s/NO/YES/

	service vsftpd start
	: apt-get update
	TERM=linux <&3 exec zsh -f
EOF


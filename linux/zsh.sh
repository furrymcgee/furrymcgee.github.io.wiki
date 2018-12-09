# run schroot with ftp server 
schroot -- bash 3<&0 -ex <<-EOF
	cd $(schroot --config | grep ^directory= | cut -d= -f2)
	cat > /etc/apt/sources.list <<-CAT
		deb [trusted=yes] ftp://localhost/debian ascii main
		deb-src [trusted=yes] ftp://localhost/debian ascii main
		deb http://deb.devuan.org/merged testing main
		deb-src http://deb.devuan.org/merged testing main
	CAT

	fuseiso -p /tmp/devuan*cd-1.iso iso
	mount overlay /srv/ftp \
		-o ro \
		-t overlay \
		-o lowerdir=iso \
		-o upperdir=debian \
		-o workdir=work \

	sed -i /etc/vsftpd.conf \
		-e /^anonymous_enable=NO$/s/NO/YES/

	service vsftpd start
	apt-get update
	TERM=linux <&3 exec zsh -f
EOF


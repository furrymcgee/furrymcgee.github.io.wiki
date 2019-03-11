#!/bin/sh
# Import Database, TYPO3 Templates and AdditionalConfiguration.php

service mysql stop
service apache2 stop

# AdditionalConfguration.php from stash
usermod www-data --shell=/bin/sh --home=/var/www &&
su - www-data <<-'SH'
	# <?php
	# $GLOBALS['TYPO3_CONF_VARS']['SYS']['encryptionKey'] = '...';
	# ?>
	git --git-dir=cms/.git show 30f47db5 \
	1>cms/typo3conf/AdditionalConfiguration.php
SH

# Initialize database
: <<-'COMMENT'
	mysql_install_db \
		--skip-auth-anonymous-user \
		--auth-root-authentication-method=socket \
		--rpm \
		--cross-bootstrap \
		--user=mysql \
		--disable-log-bin
COMMENT

# This commands are copied from debian mariadb-server package
usermod mysql --shell=/bin/sh --home=/var/lib/mysql &&
su - mysql \
0<<-'SH' \
3<<-'SQL' \
4</usr/share/mysql/mysql_system_tables.sql \
5</usr/share/mysql/mysql_performance_tables.sql \
6</usr/share/mysql/mysql_system_tables_data.sql
	
	find -delete
	seq 3 6 | while read REPLY
		do cat <&$REPLY
	done |
	sed -e /@current_hostname/d | 
	/usr/sbin/mysqld \
		--lc-messages-dir=/usr/share/mysql/english/.. \
		--bootstrap \
		--basedir=/usr \
		--datadir=/var/lib/mysql \
		--log-warnings=0 \
		--enforce-storage-engine= \
		--disable-log-bin \
		--user=mysql \
		--max_allowed_packet=8M \
		--net_buffer_length=16K
SH
	CREATE DATABASE mysql;
	USE mysql;
	SET @skip_auth_anonymous=1;
	SET @skip_auth_root_nopasswd=1;
	SET @auth_root_socket='root'; 
SQL

service mysql start

sh \
0<<-'SH' \
3<<-'TYPO3' \
4</var/www/cms/schema.sql \
5</var/www/cms/be_users.sql \
6</var/www/cms/pages.sql \
7</var/www/cms/sys_template.sql
	seq 3 7 | while read REPLY
		do cat <&$REPLY
	done |
	mysql
SH
	DROP DATABASE IF exists typo3;
	DROP USER IF exists typo3;
	CREATE DATABASE typo3;
	CREATE USER typo3 IDENTIFIED by 'strongpassword';
	USE typo3;
	GRANT ALL PRIVILEGES ON typo3.* TO 'typo3';
	-- SET GLOBAL general_log = 'ON'; 
	SET GLOBAL slow_query_log = 'ON'; 
TYPO3

service apache2 start


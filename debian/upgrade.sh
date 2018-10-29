#!/bin/bash

export LANG=C
export DEBIAN_FRONTEND=noninteractive

debconf-set-selections <<EOF
# Keymap:
# Choices: Programmer, latin1, latin1 - no dead keys
console-data	console-data/keymap/qwertz/german/standard/keymap	select	Programmer

# Keyboard layout family:
# Choices: azerty, dvorak, fgGIod, qwerty, qwertz
console-common	console-data/keymap/family	select	qwertz
console-data	console-data/keymap/family	select	qwertz

# Keyboard variant:
# Choices: Apple USB, Standard
console-data	console-data/keymap/qwertz/german/variant	select	Standard

# Keyboard layout:
# Choices: Croat, Czech, German, Hungarian, Polish, Serbian, Slovak, Slovene, Swiss
console-data	console-data/keymap/qwertz/layout	select	German

keyboard-configuration  keyboard-configuration/variant  select  English (US)
keyboard-configuration  keyboard-configuration/model    select  Generic 105-key (Intl) PC
keyboard-configuration  keyboard-configuration/compose  select  No compose key
keyboard-configuration  keyboard-configuration/altgr    select  The default for the keyboard layout

# Policy for handling keymaps:
# Choices: Select keymap from arch list, Don't touch keymap, Keep kernel keymap, Select keymap from full list
console-common	console-data/keymap/policy	select	Select keymap from arch list
console-data	console-data/keymap/policy	select	Select keymap from arch list

# Interfaces on which the DHCPv6 client sends requests:
wide-dhcpv6-client      wide-dhcpv6-client/interfaces   string

# Disable SSH password authentication for root?
openssh-server  openssh-server/permit-root-login        boolean true
EOF

debconf-set-selections <<EXIM4
# General type of mail configuration:
# Choices: internet site; mail is sent and received directly using SMTP, mail sent by smarthost; received via SMTP or fetchmail, mail se
exim4-config    exim4/dc_eximconfig_configtype  select  internet site; mail is sent and received directly using SMTP

# System mail name:
exim4-config    exim4/mailname  string  zanymumbler.jumpingcrab.com

# Other destinations for which mail is accepted:
exim4-config    exim4/dc_other_hostnames        string  zanymumbler.jumpingcrab.com

# Split configuration into small files?
#exim4-config    exim4/use_split_config  boolean false

# Keep number of DNS-queries minimal (Dial-on-Demand)?
#exim4-config    exim4/dc_minimaldns     boolean false

# IP-addresses to listen on for incoming SMTP connections:
exim4-config    exim4/dc_local_interfaces       string

# IP address or host name of the outgoing smarthost:
#exim4-config    exim4/dc_smarthost      string

# Root and postmaster mail recipient:
exim4-config    exim4/dc_postmaster     string  root

# Choices: mbox format in /var/mail/, Maildir format in home directory
#exim4-config    exim4/dc_localdelivery  select  mbox format in /var/mail/
EXIM4

# Debian Bug report logs - #732930
# apache2: upgrade squeeze->wheezy fails if httpd.conf file is missing in /etc/apache2 (was not in Squeeze)
#apt-get purge apache2 apache2-doc apache2-mpm-prefork apache2-utils apache2.2-bin apache2.2-common -y
#apt-get purge anacron xinetd locales -y
#apt-get purge exim4 -y
#apt-get install console-common libdevmapper1.02.1 -y
#apt-get install locales -t oldstable -y

#sed 's/Default-Release "squeeze"/Default-Release "wheezy"/' -i /etc/apt/apt.conf
#apt-get dist-upgrade -y
#
#sed 's/Default-Release "wheezy"/Default-Release "jessie"/' -i /etc/apt/apt.conf
#apt-get dist-upgrade -y

#apt-get install apache2 apache2-doc -y
#service apache2 stop


# APT::Default-Release increases priority
# Test apt-cache policy iceweasel
cat > /etc/apt/apt.conf.d/10default <<EOF
APT::Default-Release "testing";
Dpkg::Options {
   "--force-confnew";
};
EOF

apt-get update -y
exit
apt-get dist-upgrade -y

apt-get autoclean
apt-get autoremove -y



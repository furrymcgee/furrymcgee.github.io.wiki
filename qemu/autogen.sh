#!/bin/bash
# This script helps to install Windows XP test environment.
# The Windows XP image is startet ith Qemu.
# A VNC client is used to accept the Windows EULA.
# The telnet session will be used to install cygwin and sshd service.
# The test terminates after the qemu is closed

# The build session is started with:
# sh autogen.sh && sudo tmux new-session make -C /tmp/tmp.* VNC=192.168.33.152 && rm -rf /tmp/tmp.*

# The cygwin installation requires a share folder with cygwin-auto-install.
# Following commands will install cygwin/sshd:
# net use z: \\samba\share

## \\samba\share\cygwin-auto-install\cygwin-install.bat
# Z:\cygwin-auto-install\cygwin-install.bat
# c:\cygwin\bin\bash -l -c "sed -i /etc/fstab -e /^none/s/posix=0/posix=1/ -e '$a//samba/share /mnt smbfs noacl 0 0'"
# c:\cygwin\bin\bash -l -c "ssh-host-config --yes && cygrunsrv -S sshd"
# exit
# make 
# d:\cygwin\bin\bash -l -c "tar --same-owner -xf /cygdrive/d/cygwin.tgz -C /cygdrive/c"
# c:\cygwin\bin\bash -l -c "setfacl -kb /var/empty"
# https://helgeklein.com/setacl-studio/

# mount //samba/share /mnt -o noacl
# git submodule foreach git config --local core.fileMode false
# cat <<<gitdir:\ /mnt/cygwin-dwww/.git > ~/.git

cd -P "$(mktemp -d)"

cat > Makefile.am <<'MAKE'
SUBDIRS = testsuite

#lib_LTLIBRARIES=libtestlib.la
#libtestlib_la_SOURCES = testlib.cpp
#libtesttool_la_CFLAGS = ${MY_CFLAGS}

#bin_PROGRAMS = testtool
#testtool_SOURCES = testtool.cpp
#testtool_LDADD = libtestlib.la
#testtool_LDFLAGS = -no-install
sysconf_DATA = README

.DEFAULT_GOAL=../tmux-0/default

../VirtualXPVHD:
# Please install Windows XP Mode and \\SAMBA\share first
# The command to install Windows XP is:
# test -f /tmp/VirtualXPVHD || sh VirtualXPVHD.sh
	exit 1

.PHONY: ../tmux-0/default
../tmux-0/default: ../VirtualXPVHD
	ifconfig tap0 0
	tmux new-window -n qemu \
		"qemu-system-x86_64 --enable-kvm -cpu host -smp 1 -m 2G -netdev tap,id=tap1,ifname=tap1 -device rtl8139,netdev=tap1 -drive file=$< -device AC97 -usb -device usb-tablet -nographic -vnc :0 -chardev stdio,mux=on,id=char0 -mon chardev=char0,mode=readline -serial none ; tmux wait -S qemu"
	sleep 3
	brctl addbr br0 || true
	ifconfig br0 192.168.33.100 || exit 1
	brctl addif br0 tap0 || true
	brctl addif br0 tap1 || true
	tmux new-window \
		'DISPLAY=:0 xtigervncviewer localhost ; tmux wait -S vnc'
	tmux wait vnc # Please accept EULA and shutdown in VNC client
	tmux send-keys -t qemu system_reset Enter
	sysctl net.ipv4.ip_forward=1
	sleep 60
	make check RUNTESTFLAGS=--target_board\ telnet || read
	tmux new-window \
		"telnet -l Administrator ${VNC} ; tmux wait -S telnet"
	sleep 60
	tmux wait telnet # Please install cygwin sshd in telnet
	ssh-keygen -R "192.168.33.152" || true
	ssh-keyscan -t rsa "192.168.33.152" >> ~/.ssh/known_hosts && \
	make check RUNTESTFLAGS=--target_board\ ssh && \
	tmux new-window \
		"ssh Administrator@${VNC} LANG=C TZ=CET TERM=linux tmux; tmux wait -S ssh"
	tmux wait ssh # Use SSH login with cygwin shell
	tmux wait qemu # Quit QEMU
MAKE

cat > NEWS <<-'NEWS'
NEWS

cat > README <<-'README'
README

cat > AUTHORS <<-'AUTHORS'
AUTHORS

cat > ChangeLog <<-'ChangeLog'
ChangeLog

cat > configure.ac <<-"AUTOCONF"
	AC_PREREQ(2.50)
	AC_INIT([QEMU Test], 1, [bug@test])
	AM_INIT_AUTOMAKE([])
	AM_MAINTAINER_MODE

	dnl Search for expect.
	AC_PATH_PROG([EXPECT], [expect])
	if test -z $ac_cv_path_EXPECT ; then
	   AC_MSG_ERROR([unable to locate expect])
	fi

	dnl Check the Tcl version is >= 8.5.
	AC_MSG_CHECKING([Tcl version 8.5 or greater])
	AC_CACHE_VAL(ac_cv_dg_tcl_modern,[
	  ac_cv_dg_tcl_modern=`$EXPECT << EOF
	if @<:@ expr \\${tcl_version} >= 8.5 @:>@ then { puts yes } else { puts no }
	EOF`
	])
	if test x${ac_cv_dg_tcl_modern} = xyes ; then
	  AC_MSG_RESULT(${ac_cv_dg_tcl_modern})
	else
	  AC_MSG_ERROR([Tcl 8.5 or greater is required])
	fi

	dnl Provide an empty global site file (/dev/null) as default.
	if test x"$DEJAGNU" = x
	then
	  DEJAGNU="/dev/null"
	fi
	AC_SUBST(DEJAGNU)
	dnl Makefile.am arranges for DEJAGNU to be exported in the environment.

	AC_OUTPUT([Makefile testsuite/Makefile])

AUTOCONF

mkdir testsuite
cat > testsuite/Makefile.am <<'AUTOMAKE'
AUTOMAKE_OPTIONS = dejagnu
DEJATOOL = $(PACKAGE) # qemu-test
AM_RUNTESTFLAGS = --target_board telnet
AUTOMAKE

mkdir testsuite/qemu-test.test
cat > testsuite/qemu-test.test/test.exp <<-"TEST"
	# puts [board_info [target_info name] hostname]
	qemu-test_load $objdir/../testtool
	set spawn_id [qemu-test_start]
	set timeout 90
	standard_send [target_info name] "net use z: [board_info [target_info name] sharename]\r"
	expect {
		"The command completed successfully." {
			pass "The command completed successfully."
		}
		"System error 53" {
			fail "The network path was not found."
		}
		"[board_info [target_info name] username][board_info [target_info name] prompt]" {
			puts $expect_out(buffer)
		}
		timeout {
			fail "timeout ([board_info [target_info name] username][board_info [target_info name] prompt])"
		}
		eof {
			fail "eof"
		}
		default {
			fail "default"
		}
	}
TEST

mkdir testsuite/boards
cat > testsuite/boards/ssh.exp <<-"BOARD"
	puts "I am ssh.exp"
	#set_board_info nfsdir /tmp/nfs
	#set_board_info nfsroot_server 127.0.0.11
	set_board_info hostname 192.168.33.152
	set_board_info username Administrator
	set_board_info rsh_prog rsh
	set_board_info prompt \\\$
	set_board_info sharename \\\\\\\\samba\\\\share
BOARD

cat > testsuite/boards/telnet.exp <<-"BOARD"
	puts "I am telnet.exp"
	#set_board_info nfsdir /tmp/nfs
	#set_board_info nfsroot_server 127.0.0.11
	set_board_info hostname 192.168.33.152
	set_board_info username Administrator
	set_board_info rsh_prog telnet
	set_board_info prompt >
	set_board_info commandline 23
	set_board_info sharename \\\\samba\\share
BOARD

mkdir testsuite/lib
cat > testsuite/lib/qemu-test.exp <<-"TOOL"
	puts "I am lib/qemu-test.exp"

	proc qemu-test_load { arg } {
		global objdir
		puts $objdir
	}

	proc qemu-test_start {} {
		set spawn_id [standard_spawn [target_info name] [board_info [target_info name] commandline] ]
			expect {
				"login:" {
					puts $expect_out(buffer)
				}
				"password:" {
					puts $expect_out(buffer)
				}
		}

		standard_send [target_info name] "[board_info [target_info name] username]\r"
		expect {
			"[board_info [target_info name] prompt]" {
				puts $expect_out(buffer)
			}
			timeout {
				fail "timeout ([board_info [target_info name] prompt])"
			}
		}
		return [board_info [target_info name] fileid]
	} 

	proc qemu-test_exit {} {
	}

	proc qemu-test_version {} {
	}

	proc qemu-test_test {test } {
		fail 1111
	}
TOOL

cat > testsuite/lib/bc.exp <<-'BC'
	proc bc_load { arg } {
		#
	}

	proc bc_start {} {
		global spawn_id
		spawn bc
		sleep 1
	} 

	proc bc_exit {} {
		send "quit\n"
	}

	proc bc_version {} {
		return "unknown"
	}

	proc bc_test {expr result} {
		send "$expr\n"
		expect "$expr\r\n"
		
		expect {
			-gl "$result\r\n" { pass "$expr" }
			"*\r\n"           { fail "$expr" }
			timeout           { fail "(timeout) $expr" }
		}
	}
BC

mkdir testsuite/config
cat > testsuite/config/default.exp <<-"DEFAULT"
	puts "I am default.exp"
DEFAULT

cat > testsuite/config/base-config.exp <<-"CONFIG"
	puts "I am base-config.exp"
	lappend boards_dir "${srcdir}/boards"
CONFIG

mkdir testsuite/bc.test
cat > testsuite/bc.test/expr.exp <<-"EXPR"
	bc_start
	bc_test   "2+2"    "4"
	bc_test   "7*9"   "63"
	bc_test   "3-7"   "-4"
EXPR

autoreconf --install
sh configure

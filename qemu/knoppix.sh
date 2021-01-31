#!/bin/sh
qemu-system-x86_64 --enable-kvm --cpu host -netdev tap,id=tap1,ifname=tap1 -device rtl8139,netdev=tap1 -m 2G -drive media=cdrom,file=/boot/knoppix.iso,readonly -nographic -vnc :0 -chardev stdio,mux=on,id=char0 -mon chardev=char0,mode=readline -serial none

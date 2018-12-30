#!/bin/sh
# https://www.busybox.net/live_bbox/live_bbox.html

export PATH=/bin
export HOME=/
export TERM=vt100

mount -t proc none /proc
mount -t sysfs none /sys
mount -t devpts none /dev/pts
mount -t ramfs none /tmp

stty -F /dev/ttyS0 rows 30

echo
top -mbn1
echo "Type 'busybox' to see the list of available commands."
while true; do
        setsid sh -c 'exec sh </dev/ttyS0 >/dev/ttyS0 2>&1'
done

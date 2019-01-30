#!/bin/sh
# erase uuid and trailer in a pdf document
bbe -b /uuid:/:41 -e 'f 5 \x00' | \
tac | \
bbe -e L\ 1 -b '/[</:34' -e 'f 2 \x00' | \
bbe -e L\ 1 -b '/> </:35' -e 'f 3 \x00' | \
tac 


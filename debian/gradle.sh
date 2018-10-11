#!/bin/bash
# create gradle-3.3.0-1 package for debian
# https://www.debian.org/doc/manuals/maint-guide/index.en.html
set -e
set -x

## Install dependencies
apt install packaging-dev -y
apt build-dep gradle -y

# Build with debug symbols (objcopy --only-keep-debug)

git init gradle-3.3.0
cd gradle-3.3.0
git remote add origin https://anonscm.debian.org/git/pkg-java/gradle.git
git remote add upstream https://github.com/gradle/gradle.git
git fetch --all
git checkout debian/3.2.1-1
git rebase v3.2.1 v3.3.0 --onto debian/3.2.1-1 --strategy=recursive --strategy-option=ours || \
    while ! git rebase --continue; do 
        git rm $(git ls-files -u | cut -f2 )
    done

wget -O- http://paste.debian.net/downloadh/2d45d7c3 | \
    patch -p1

dch --newversion 3.3.0-1 "Merge upstream v3.3.0"
dh_make --indep --yes --createorig || true

debuild

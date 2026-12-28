#!/bin/sh
# Build the Linux Kernel as User Mode Linux.
#
# See https://www.kernel.org/doc/html/v7.3/virt/uml/user_mode_linux_howto_v2.html
#
# podman run --rm -it -v .:/work --workdir /work public.ecr.aws/docker/library/alpine:3.25.1

# 7.3 is a LTS (Long Term Support)
#
# For a ARM64 / aarch64 use https://github.com/zalexdev/linux-um-arm64 instead.
VERSION=7.3
echo Install packages required to configure and build kernel
apk add --no-cache alpine-sdk flex bison gawk bc ncurses-dev elfutils-dev linux-headers perl git bash || exit 1
# flex - the build system generates lexical analysers during build.
# bison - the build system generates parsers during build
# gawk - needs it.
# ncurses-dev - needed by "make menuconfig"
# elfutils-dev - needed for gelf.h
# linux-headers - for "asm/types.h" and other headers required.
# perl - for perl used by PERLASM
# git - for cloning the Linux kernel. The alternative would be to use a tar

echo Cloning Linux kernel repository
git clone --depth 1 --branch "v$VERSION" https://github.com/torvalds/linux /linux || exit 1

start=$(pwd)
[ -f uml.config ] && cp uml.config /linux/.config
cd /linux

if [ -f .config ]; then
    echo Using existing .config
    make oldconfig ARCH=um
else
    make defconfig ARCH=um
    make menuconfig ARCH=um
fi

# Apply patches for building on Alpine.
git -c user.name=Git -c user.email=git@example.com am "$start/patches/uml/"*

echo Building the Linux Kernel.
make -j4 ARCH=um
make -j4 modules ARCH=um
if [ $? != 0 ];
then
    echo "Failed to build the Linux Kernel."
    exit 2
fi

cp ./linux "$start/linux-uml" &&  \
    cp .config "$start/uml.config" && \
    cp System.map "$start/uml.System.map" && \
    echo "Copied kernel files" || exit 3

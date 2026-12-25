#!/bin/bash
set -eu
runuser -u builder -- bash /builder/compile.sh

cd openwrt/bin/targets/bcm27xx/bcm2711
prefix=openwrt-bcm27xx-bcm2711-rpi-4
cp "$prefix"-ext4-{factory,sysupgrade}.img.gz "$prefix.manifest" {config,feeds,version}.buildinfo /out/
cp openwrt-imagebuilder-bcm27xx-bcm2711.*.tar.zst /out/imagebuilder.tar.zst
cd packages
tar -cf /out/kmods.tar kmod-*.apk
cd /out
sha256sum "$prefix"-ext4-{factory,sysupgrade}.img.gz "$prefix.manifest" imagebuilder.tar.zst kmods.tar \
	{config,feeds,version}.buildinfo > sha256sums

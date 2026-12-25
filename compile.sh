#!/bin/bash
set -eu

snapshot=https://downloads.openwrt.org/snapshots/targets/bcm27xx/bcm2711
git init -q openwrt
cd openwrt
curl -fsSL "$snapshot/profiles.json" -o ../profiles.json
commit=$(jq -er .git_commit ../profiles.json)
git fetch --depth=1 https://github.com/openwrt/openwrt.git "$commit"
git checkout -qf --detach FETCH_HEAD
jq -er .version_code ../profiles.json > version
curl -fsSL "$snapshot/feeds.buildinfo" -o feeds.conf
./scripts/feeds update -a
./scripts/feeds install -a

cp /builder/rpi-4.config .config
make defconfig
make -j"$(nproc)"

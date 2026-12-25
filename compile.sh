#!/bin/bash
set -eu

git init -q openwrt
cd openwrt
commit=$(jq -er .commit /snapshot/upstream.json)
git fetch --depth=1 https://github.com/openwrt/openwrt.git "$commit"
git checkout -qf --detach FETCH_HEAD
jq -er .revision /snapshot/upstream.json > version
cp /snapshot/feeds.buildinfo feeds.conf
./scripts/feeds update -a
./scripts/feeds install -a

cp /builder/rpi-4.config .config
make defconfig
make -j"$(nproc)"

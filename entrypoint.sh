#!/bin/bash
set -eu
if [[ ! -d /snapshot ]]; then
  bash /builder/snapshot.sh fetch /snapshot
fi
runuser -u builder -- bash /builder/compile.sh

cd openwrt/bin/targets/bcm27xx/bcm2711
cmp feeds.buildinfo /snapshot/feeds.buildinfo
jq -e --slurpfile source /snapshot/upstream.json --arg commit "$BUILDER_COMMIT" \
  --arg hash "$(bash /builder/snapshot.sh hash)" '
  select(.version_code == $source[0].revision and .git_commit == $source[0].commit) |
  {upstream: $source[0], builder: {commit: $commit, config_hash: $hash}, kernel: .linux_kernel}
' profiles.json > /out/build.json
prefix=openwrt-bcm27xx-bcm2711-rpi-4
cp "$prefix"-ext4-{factory,sysupgrade}.img.gz "$prefix.manifest" {config,feeds,version}.buildinfo /out/
cp openwrt-imagebuilder-bcm27xx-bcm2711.*.tar.zst /out/imagebuilder.tar.zst
cd packages
tar -cf /out/kmods.tar kmod-*.apk
cd /out
sha256sum build.json "$prefix"-ext4-{factory,sysupgrade}.img.gz "$prefix.manifest" imagebuilder.tar.zst kmods.tar \
	{config,feeds,version}.buildinfo > sha256sums

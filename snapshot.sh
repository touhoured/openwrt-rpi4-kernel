#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
case "$1" in
  hash)
    sha256sum Containerfile build.sh compile.sh entrypoint.sh rpi-4.config snapshot.sh | sha256sum | cut -d' ' -f1
    ;;
  fetch)
    base=https://downloads.openwrt.org/snapshots/targets/bcm27xx/bcm2711
    mkdir -p "$2"
    cd "$2"
    for file in sha256sums profiles.json feeds.buildinfo; do
      curl -fsSL "$base/$file" -o "$file"
    done
    for file in profiles.json feeds.buildinfo; do
      grep -F " *$file" sha256sums | sha256sum -c -
    done
    jq -e '{revision: .version_code, commit: .git_commit, kernel: .linux_kernel}' profiles.json > upstream.json
    ;;
esac

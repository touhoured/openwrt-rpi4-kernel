#!/bin/sh
set -eu
builder=$(dirname "$(realpath "$0")")
mkdir -p bin/upstream
podman build --network=host -t localhost/openwrt-rpi4 "$builder"
podman run --rm --network=host \
	-e BUILDER_COMMIT="$(git -c safe.directory="$builder" -C "$builder" rev-parse HEAD)" \
	-v openwrt-rpi4-source:/work \
	-v "$builder:/builder:ro" \
	-v "$PWD/bin/upstream:/out" \
	"$@" localhost/openwrt-rpi4 bash /builder/entrypoint.sh

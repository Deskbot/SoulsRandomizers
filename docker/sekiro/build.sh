#!/bin/sh
# Builds the Sekiro randomizer inside Docker and writes it to build/sekiro/randomizer.
#
# Usage: docker/sekiro/build.sh [--refresh-deps]
#   --refresh-deps  re-clone SoulsIds, SoulsFormatsNEXT and yet-another-tab-control
#                   (otherwise the copies cached in the image from its first build are reused)
set -eu

repo="$(cd "$(dirname "$0")/../.." && pwd)"
image=soulsrandomizers-sekiro-build

no_cache=
if [ "${1:-}" = "--refresh-deps" ]; then
    no_cache=--no-cache
elif [ -n "${1:-}" ]; then
    echo "Unknown argument: $1" >&2
    exit 1
fi

docker build $no_cache -t "$image" "$repo/docker/sekiro"

mkdir -p "$repo/build/sekiro"
# The NuGet volume keeps downloaded packages between runs so later builds are faster.
docker run --rm \
    -v "$repo:/repo:ro" \
    -v "$repo/build/sekiro:/out" \
    -v soulsrandomizers-nuget:/root/.nuget/packages \
    -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    "$image"

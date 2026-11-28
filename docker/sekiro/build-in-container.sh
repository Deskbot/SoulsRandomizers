#!/bin/sh
# Runs inside the container. Expects:
#   /repo  the SoulsRandomizers checkout, mounted read-only
#   /out   an empty-or-old output directory, mounted read-write
#   HOST_UID / HOST_GID  so the output is owned by the host user rather than root
set -eu

# Build from a copy, so bin/ and obj/ folders (owned by root) never land in the host checkout.
# The copy sits next to the cloned dependencies so the project's relative paths resolve.
echo "Copying source..."
rm -rf /src/SoulsRandomizers
mkdir -p /src/SoulsRandomizers
tar -C /repo --exclude=.git --exclude=build --exclude='*/bin' --exclude='*/obj' --exclude='dists/Vanilla' -cf - . \
    | tar -C /src/SoulsRandomizers -xf -

# EnableWindowsTargeting allows building the Windows Forms app on Linux.
# GameConstants=SDT compiles only the Sekiro parts of RandomizerCommon.
echo "Building..."
dotnet publish /src/SoulsRandomizers/SekiroRandomizer/SekiroRandomizer.csproj \
    -c Release -o /tmp/publish \
    -p:EnableWindowsTargeting=true -p:GameConstants=SDT

# Assemble a folder that can replace Sekiro/randomizer. The exe reads its data from dists/
# relative to its working directory, so the repo's dists must ship alongside it.
echo "Assembling output..."
rm -rf /out/randomizer
mkdir -p /out/randomizer
cp -r /tmp/publish/. /out/randomizer/
cp -r /src/SoulsRandomizers/dists /out/randomizer/dists

chown -R "${HOST_UID:-0}:${HOST_GID:-0}" /out/randomizer
echo "Done: build/sekiro/randomizer"

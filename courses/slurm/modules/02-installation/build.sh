#!/bin/bash
# Disposable Debian 13 builder. Supply a separately authenticated release digest.
set -euo pipefail
(( EUID != 0 )) || { echo "Run as a build user with sudo" >&2; exit 1; }
archive=$(realpath -- "${1:?release tarball}")
digest=${2:?trusted SHA256}
[[ $digest =~ ^[0-9a-f]{64}$ ]]
work=$(mktemp -d "$HOME/slurm-build.XXXXXXXX")
echo "Private output: $work"
cd "$work"
cp -- "$archive" source.tar.bz2
printf '%s  source.tar.bz2\n' "$digest" | sha256sum -c -
tar -xjf source.tar.bz2
cd slurm-26.11.1
test -s debian/control
sudo apt-get update
sudo apt-get install build-essential fakeroot devscripts equivs libmunge-dev libhwloc-dev libdbus-1-dev
sudo mk-build-deps -i -r debian/control
dpkg-checkbuilddeps
debuild -b -uc -us 2>&1 | tee ../build.log
cd ..
sha256sum ./*.deb > SHA256SUMS
for pkg in ./*.deb; do
  dpkg-deb -f "$pkg" Package Version Architecture Depends
  dpkg-deb -c "$pkg"
done > manifest

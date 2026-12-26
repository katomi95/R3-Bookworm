#!/bin/bash
# Run in a fresh, private Linux workspace in a private mount namespace.
set -euo pipefail
export LC_ALL=C DEBIAN_FRONTEND=noninteractive
src=$(cd "$(dirname "$0")" && pwd)
[ "$(id -u)" = 0 ] && [ ! -e rootfs ] || { echo 'Use root in a fresh directory'; exit 1; }
export GNUPGHOME="$PWD/gpg"
mkdir -pm 700 "$GNUPGHOME" keys
key() {
  curl -fsSL --retry 3 "https://ftp-master.debian.org/keys/$1.asc" -o "$1.asc"
  test "$(gpg --batch --show-keys --with-colons "$1.asc" | awk -F: '$1=="fpr" {print $10; exit}')" = "$2"
  gpg --batch --yes --dearmor -o "keys/$1.gpg" "$1.asc"
}
key archive-key-12 B8B80B5B623EAB6AD8775C45B7C5D7D6350947F8
key archive-key-12-security 05AB90340C0C5E797F44A8C8254CF3B5AEC0A8F0
inc=$(xargs < "$src/packages" | tr ' ' ',')
mmdebstrap --mode=root --architecture=i386 --variant=minbase --include="$inc" \
 --keyring="$PWD/keys" --aptopt='Acquire::Retries "4"' \
 --aptopt='Acquire::Languages "none"' --aptopt='APT::Install-Recommends "false"' \
 --dpkgopt='path-exclude=/usr/share/locale/*' --dpkgopt='path-include=/usr/share/locale/ja*/*' \
 --dpkgopt='path-exclude=/usr/share/man/*' --dpkgopt='path-exclude=/usr/share/doc/*' \
 --dpkgopt='path-include=/usr/share/doc/*/copyright' \
 bookworm rootfs 'deb https://deb.debian.org/debian bookworm main' \
 'deb https://deb.debian.org/debian-security bookworm-security main'
chroot rootfs dpkg --audit
chroot rootfs dpkg --print-architecture

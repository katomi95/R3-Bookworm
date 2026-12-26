#!/bin/bash
# Configuration of the disposable mmdebstrap tree, never of the build host.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
r=$(realpath rootfs)
[[ $r == "$PWD/rootfs" && -f "$r/etc/debian_version" && $(id -u) == 0 ]]
test "$(chroot "$r" dpkg --print-architecture)" = i386
test -x "$r/usr/lib/xorg/Xorg.wrap"
kernel=$(basename "$r"/boot/vmlinuz-*)
[[ $kernel == vmlinuz-*-686 ]]
! grep -q '^CONFIG_X86_PAE=y' "$r/boot/config-${kernel#vmlinuz-}" || exit 1
chroot "$r" /bin/bash <<'SETUP'
set -eu
export LC_ALL=C
echo 'r3' >/etc/hostname
printf '127.0.0.1 localhost\n127.0.1.1 r3\n::1 localhost ip6-localhost ip6-loopback\n' >/etc/hosts
ln -sf /usr/share/zoneinfo/Asia/Tokyo /etc/localtime
echo Asia/Tokyo >/etc/timezone
printf 'ja_JP.UTF-8 UTF-8\n' >/etc/locale.gen
locale -a | grep -qi '^ja_JP.utf8$' || locale-gen
echo 'LANG=C.UTF-8' >/etc/default/locale
sed -i -e 's/^XKBMODEL=.*/XKBMODEL="jp106"/' -e 's/^XKBLAYOUT=.*/XKBLAYOUT="jp"/' /etc/default/keyboard
setupcon --save-only
echo 'allowed_users=console' >/etc/X11/Xwrapper.config
echo 'needs_root_rights=auto' >>/etc/X11/Xwrapper.config
if ! id r3 >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo,audio,video,plugdev r3
fi
passwd -l root
passwd -l r3
mkdir -p /etc/systemd/system/getty@tty1.service.d /etc/systemd/network /etc/systemd/logind.conf.d
cat >/etc/systemd/system/getty@tty1.service.d/50-r3-live.conf <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin r3 --noclear %I $TERM
EOF
cat >/etc/systemd/logind.conf.d/50-r3.conf <<'EOF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleSuspendKey=ignore
EOF
cat >/etc/systemd/network/20-wired.network <<'EOF'
[Match]
Name=en* eth*
Type=ether
[Network]
DHCP=ipv4
IPv6AcceptRA=yes
EOF
systemctl enable systemd-networkd.service systemd-resolved.service
systemctl disable systemd-networkd-wait-online.service || :
ln -sfn ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
printf 'r3 ALL=(root) NOPASSWD: /usr/local/sbin/r3-install ""\n' >/etc/sudoers.d/r3-live
chmod 0440 /etc/sudoers.d/r3-live
visudo -cf /etc/sudoers
mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nStorage=volatile\nRuntimeMaxUse=12M\n' >/etc/systemd/journald.conf.d/r3.conf
printf 'RESUME=none\n' >/etc/initramfs-tools/conf.d/resume
cat >/etc/initramfs-tools/modules <<'EOF'
ata_piix
sd_mod
sr_mod
usb_storage
uas
ehci_pci
uhci_hcd
squashfs
overlay
isofs
EOF
: >/etc/machine-id
rm -f /var/lib/dbus/machine-id /var/lib/systemd/random-seed
ln -s /etc/machine-id /var/lib/dbus/machine-id
printf 'deb https://deb.debian.org/debian bookworm main\ndeb https://deb.debian.org/debian-security bookworm-security main\n' >/etc/apt/sources.list
echo 'APT::Install-Recommends "false";' >/etc/apt/apt.conf.d/80r3
fc-cache -s
SETUP
if [ ! -e .initramfs-ready ]; then
  mount -t proc proc "$r/proc"
  mount --rbind /dev "$r/dev"
  mount --rbind /sys "$r/sys"
  trap 'umount -R "$r/sys"; umount -R "$r/dev"; umount "$r/proc"' EXIT
  chroot "$r" update-initramfs -u -k "${kernel#vmlinuz-}"
  umount -R "$r/sys"
  umount -R "$r/dev"
  umount "$r/proc"
  trap - EXIT
  touch .initramfs-ready
fi
chroot "$r" dpkg-query -W -f='${binary:Package}\t${Version}\t${Architecture}\n' >manifest.tsv
du -sh "$r"

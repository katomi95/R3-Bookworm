#!/bin/bash
# Use after configure.sh. The only writable paths are in this build directory.
set -euo pipefail
export LC_ALL=C
src=$(cd "$(dirname "$0")" && pwd)
r=$(realpath rootfs)
[[ $(id -u) == 0 && "$r" = "$PWD/rootfs" && -e .initramfs-ready && -f "$r/etc/debian_version" ]]
if findmnt -rn -o TARGET | grep -q "^$r/"; then echo "Unexpected mount below rootfs"; exit 1; fi
h=$r/home/r3
mkdir -p "$h"/{.config/fcitx5,Notes} "$r"/usr/local/{bin,sbin,share/r3}
for file in r3-session r3-term r3-note r3-ssh r3-welcome r3-info r3-power r3-help r3-net; do
  bash -n "$src/$file"
  install -m755 "$src/$file" "$r/usr/local/bin/"
done
for file in r3-install r3-video; do
  bash -n "$src/$file"
  install -m755 "$src/$file" "$r/usr/local/sbin/"
done
install -m644 "$src/r3-video.service" "$r/etc/systemd/system/"
chroot "$r" systemctl enable r3-video.service
printf 'r3 ALL=(root) NOPASSWD: /usr/bin/systemctl poweroff, /usr/bin/systemctl reboot\n' >"$r/etc/sudoers.d/r3-power"
chmod 440 "$r/etc/sudoers.d/r3-power"
touch "$r/etc/r3-network-enabled"
printf 'r3 ALL=(root) NOPASSWD: /usr/local/sbin/r3-install "", /usr/local/bin/r3-net ""\n' >"$r/etc/sudoers.d/r3-live"
chmod 440 "$r/etc/sudoers.d/r3-live"
chroot "$r" visudo -c
install -m644 "$src/guide.txt" "$r/usr/local/share/r3/"
bash -n "$src/ipw-setup"
install -D -m755 "$src/ipw-setup" "$r/usr/local/lib/r3/ipw-setup"
install -m644 "$src/90-r3-wext.conf" "$r/usr/local/share/r3/"
# Public media never contain the optional firmware package.
[[ ! -e "$r/usr/local/share/r3/ipw" && ! -e "$r/lib/firmware/ipw2200-bss.fw" ]]
install -m644 "$src/../LICENSE" "$src/../NOTICE.txt" "$r/usr/local/share/r3/"
install -m644 "$src/profile" "$h/.bash_profile"
install -m755 "$src/xinitrc" "$h/.xinitrc"
install -m644 "$src/jwmrc" "$h/.jwmrc"
install -m644 "$src/Xresources" "$h/.Xresources"
install -m644 "$src/uim" "$h/.uim"
install -m644 "$src/profile-fcitx" "$h/.config/fcitx5/profile"
install -m644 "$src/fcitx-config" "$h/.config/fcitx5/config"
chroot "$r" chown -R r3:r3 /home/r3
chmod 700 "$h"
ln -sfn /etc/locale.alias "$r/usr/share/locale/locale.alias"
touch "$r/etc/r3-live"
printf 'R3 v3.1   /   Debian 12 i386\n' >"$r/etc/issue"
: >"$r/etc/motd"
: >"$r/etc/machine-id"
mkdir -p iso/{live,isolinux}
cp "$r"/boot/vmlinuz-*-686 iso/live/vmlinuz
cp "$r"/boot/initrd.img-*-686 iso/live/initrd.img
cp manifest.tsv iso/live/
cp "$src/isolinux.cfg" iso/isolinux/
sl=${SYSLINUX_ROOT:-/usr/lib}
mkdir -p iso/licenses
install -m644 "$src/../LICENSE" "$src/../NOTICE.txt" iso/
install -m644 "$sl/../share/doc/isolinux/copyright" iso/licenses/SYSLINUX.copyright
install -m644 "$sl/../share/doc/syslinux-common/copyright" iso/licenses/syslinux-common.copyright
install -m644 "$r/usr/share/common-licenses/"{GPL-2,GPL-3,LGPL-2,LGPL-2.1} iso/licenses/
cp "$sl/ISOLINUX/isolinux.bin" iso/isolinux/
cp "$sl/syslinux/modules/bios/"{ldlinux.c32,menu.c32,libutil.c32,libcom32.c32} iso/isolinux/
mksquashfs rootfs iso/live/filesystem.squashfs -noappend -comp zstd -Xcompression-level 12 -b 256K -processors 4 -no-progress -no-exports
(cd iso/live && sha256sum filesystem.squashfs vmlinuz initrd.img > SHA256SUMS)
out=R3-Bookworm-v3.1-i386.iso
xorriso -as mkisofs -o "$out" -iso-level 3 -r -J -joliet-long -V R3_BOOKWORM_31 \
  -isohybrid-mbr "$sl/ISOLINUX/isohdpfx.bin" -partition_offset 16 \
  -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 \
  -boot-info-table iso
sha256sum "$out" >"$out.sha256"
ls -lh "$out"
xorriso -indev "$out" -report_el_torito plain -report_system_area plain

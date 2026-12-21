#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$ROOT/airootfs/usr/local/bin/cyber-install"

test -f "$ROOT/profiledef.sh"
test -f "$ROOT/pacman.conf"
test -f "$ROOT/packages.x86_64"
test -f "$INSTALLER"

# Boot profile and installed desktop packages.
grep -q 'uefi.systemd-boot' "$ROOT/profiledef.sh"
grep -q 'bios.syslinux' "$ROOT/profiledef.sh"
for package in base linux xorg-server i3-wm networkmanager firefox thunar pipewire pipewire-pulse wireplumber; do
  grep -qx "$package" "$ROOT/packages.x86_64"
done
! grep -Eq '^lightdm(-gtk-greeter)?$' "$ROOT/packages.x86_64"

# Shell syntax and build cleanup safety.
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"
! grep -Eq '^pacman -Sy([[:space:]]|$)' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^[:space:]]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

# Installer must identify and revalidate the Live device and target disk.
grep -q 'findmnt -nro SOURCE /run/archiso/bootmnt' "$INSTALLER"
grep -q 'lsblk -s -nrpo MAJ:MIN' "$INSTALLER"
grep -q 'TARGET_MM' "$INSTALLER"
grep -q 'assert_target_safe' "$INSTALLER"
grep -q 'now_rm' "$INSTALLER"
grep -q 'mount_tracked' "$INSTALLER"
grep -q 'mountpoint -q -- "$target"' "$INSTALLER"
! grep -Fq 'umount -R /mnt' "$INSTALLER"
grep -q 'Не удалось определить Live-носитель; установка запрещена' "$INSTALLER"
grep -q 'ERASE $DISK' "$INSTALLER"
grep -q 'lsblk -dnro TYPE' "$INSTALLER"
grep -q 'udevadm settle' "$INSTALLER"
grep -q 'mountpoint -q /mnt' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
grep -q 'wipefs -af "$DISK"' "$INSTALLER"
grep -q 'parted -s "$DISK" mklabel gpt' "$INSTALLER"
grep -q 'pacstrap .*firefox thunar pipewire pipewire-pulse wireplumber' "$INSTALLER"
! grep -q '/tmp/cyberos-pass' "$INSTALLER"

# No root auto-login or automatic installer launch.
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

echo "CyberOS profile/safety tests: PASS"

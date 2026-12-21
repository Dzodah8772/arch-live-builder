#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$ROOT/airootfs/usr/local/bin/cyber-install"

test -f "$ROOT/profiledef.sh"
test -f "$ROOT/pacman.conf"
test -f "$ROOT/packages.x86_64"
test -f "$ROOT/airootfs/usr/local/bin/cyber-install"

# i3-wm supplies this session entry; a profile overlay would conflict during pacman install.
test ! -f "$ROOT/airootfs/usr/share/xsessions/i3.desktop"

grep -q 'uefi.systemd-boot' "$ROOT/profiledef.sh"
grep -q 'bios.syslinux' "$ROOT/profiledef.sh"
grep -q '^base$' "$ROOT/packages.x86_64"
grep -q '^linux$' "$ROOT/packages.x86_64"
grep -q '^xorg-server$' "$ROOT/packages.x86_64"
grep -q '^i3-wm$' "$ROOT/packages.x86_64"
grep -q '^networkmanager
bash -n "$ROOT/build.sh"
! grep -Eq '^pacman -Sy([[:space:]]|$)' "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'pacstrap .*firefox thunar pipewire pipewire-pulse wireplumber' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
grep -q '^firefox
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
grep -q '^thunar
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
grep -q '^pipewire
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
grep -q '^pipewire-pulse
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
grep -q '^wireplumber
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"
! grep -Eq '^lightdm(-gtk-greeter)?
bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"
 "$ROOT/packages.x86_64"

bash -n "$ROOT/build.sh"
bash -n "$INSTALLER"

# Destructive installer safeguards: fail closed and compare canonical device IDs.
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
grep -q 'find /mnt -mindepth 1 -maxdepth 1' "$INSTALLER"
grep -q 'lsblk -lnpo PATH,PARTN' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
! grep -q 'agetty --autologin root' "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf" 2>/dev/null || {
  echo "Root autologin must not be enabled." >&2; exit 1;
}
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"

grep -q 'wipefs -af "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'введите ERASE' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'ERASE $DISK' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'lsblk -dnro TYPE "$DISK"' "$INSTALLER"
grep -q 'lsblk -nrpo MOUNTPOINT "$DISK"' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q '/sys/firmware/efi' "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -q '/tmp/cyberos-pass' "$ROOT/airootfs/usr/local/bin/cyber-install"
grep -q 'parted -s "$DISK" mklabel gpt' "$ROOT/airootfs/usr/local/bin/cyber-install"

# Regression checks: preserve a mounted output directory, clear its contents only,
# and verify generated ISO checksums.
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^\n]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/safety tests: PASS"

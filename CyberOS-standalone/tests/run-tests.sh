#!/usr/bin/env bash
set -euo pipefail
trap 'status=$?; echo "FAILED at line $LINENO: $BASH_COMMAND (exit $status)" >&2' ERR

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$ROOT/airootfs/usr/local/bin/cyber-install"

# Required profile files.
test -f "$ROOT/profiledef.sh"
test -f "$ROOT/pacman.conf"
test -f "$ROOT/packages.x86_64"
test -f "$INSTALLER"
test -f "$ROOT/airootfs/etc/pacman.d/hooks/90-cyber-live-user.hook"
test -f "$ROOT/airootfs/usr/local/bin/cyber-create-live-user"
test -x "$ROOT/airootfs/usr/local/bin/cyber-create-live-user"
test -f "$ROOT/airootfs/etc/sudoers.d/cyber-install"
test -f "$ROOT/airootfs/etc/skel/.bash_profile"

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
bash -n "$ROOT/airootfs/usr/local/bin/cyber-create-live-user"
! grep -Eq '^pacman -Sy([[:space:]]|$)' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^[:space:]]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'SQUASHFS="$WORK_DIR/iso/arch/x86_64/airootfs.sfs"' "$ROOT/build.sh"
grep -Fq 'unsquashfs -cat "$SQUASHFS" usr/local/bin/cyber-create-live-user' "$ROOT/build.sh"
grep -Fq 'unsquashfs -cat "$SQUASHFS" etc/passwd' "$ROOT/build.sh"
! grep -Fq 'LIVE_ROOT="$WORK_DIR/x86_64/airootfs"' "$ROOT/build.sh"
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
grep -q 'lsblk -nrpo PATH,PARTN,TYPE,PKNAME' "$INSTALLER"
grep -q 'find_target_partition' "$INSTALLER"
grep -q 'PKNAME' "$INSTALLER"
grep -q 'assert_partition_safe "$P1" 1' "$INSTALLER"
grep -q 'assert_partition_safe "$P2" 2' "$INSTALLER"
grep -Fq '[[ "$parent_mm" == "$TARGET_MM" ]]' "$INSTALLER"
grep -q '/sys/firmware/efi' "$INSTALLER"
grep -q 'wipefs -af "$DISK"' "$INSTALLER"
grep -q 'parted -s "$DISK" mklabel gpt' "$INSTALLER"
grep -q 'pacstrap .*firefox thunar pipewire pipewire-pulse wireplumber' "$INSTALLER"
grep -Fq "sed -i 's/^MODULES=()/MODULES=(btrfs)/' /etc/mkinitcpio.conf" "$INSTALLER"
grep -q 'mkinitcpio -P' "$INSTALLER"
! grep -q '/tmp/cyberos-pass' "$INSTALLER"

# No root auto-login or automatic installer launch; live user is non-root.
test ! -f "$ROOT/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
test ! -f "$ROOT/airootfs/root/.bash_profile"
grep -q 'useradd --create-home --user-group --password .* cyber' "$ROOT/airootfs/usr/local/bin/cyber-create-live-user"
grep -q 'Target = base' "$ROOT/airootfs/etc/pacman.d/hooks/90-cyber-live-user.hook"
grep -Fq 'Exec = /usr/bin/bash /usr/local/bin/cyber-create-live-user' "$ROOT/airootfs/etc/pacman.d/hooks/90-cyber-live-user.hook"
grep -Fq '["/usr/local/bin/cyber-create-live-user"]="0:0:755"' "$ROOT/profiledef.sh"
grep -q 'remove from airootfs!' "$ROOT/airootfs/etc/pacman.d/hooks/90-cyber-live-user.hook"
grep -Fq 'cyber ALL=(root) NOPASSWD: /usr/local/bin/cyber-install' "$ROOT/airootfs/etc/sudoers.d/cyber-install"
grep -Fq 'exec startx' "$ROOT/airootfs/etc/skel/.bash_profile"
! grep -q 'cyber-install' "$ROOT/airootfs/etc/skel/.bash_profile"
grep -Fq '"/etc/sudoers.d/cyber-install"]="0:0:440"' "$ROOT/profiledef.sh"
grep -Fq '/usr/local/bin/cyber-create-live-user' "$ROOT/profiledef.sh"

echo "CyberOS profile/safety tests: PASS"

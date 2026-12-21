#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

test -f "$ROOT/profiledef.sh"
test -f "$ROOT/pacman.conf"
test -f "$ROOT/packages.x86_64"
test -f "$ROOT/airootfs/usr/local/bin/cyber-install"

# Boot profile and core packages.
grep -q 'uefi.systemd-boot' "$ROOT/profiledef.sh"
grep -q 'bios.syslinux' "$ROOT/profiledef.sh"
grep -q '^base$' "$ROOT/packages.x86_64"
grep -q '^linux$' "$ROOT/packages.x86_64"
grep -q '^xorg-server$' "$ROOT/packages.x86_64"
grep -q '^i3-wm$' "$ROOT/packages.x86_64"
grep -q '^networkmanager$' "$ROOT/packages.x86_64"
grep -q '^firefox$' "$ROOT/packages.x86_64"
grep -q '^thunar$' "$ROOT/packages.x86_64"
grep -q '^pipewire$' "$ROOT/packages.x86_64"
grep -q '^pipewire-pulse$' "$ROOT/packages.x86_64"
grep -q '^wireplumber$' "$ROOT/packages.x86_64"
! grep -Eq '^lightdm(-gtk-greeter)?$' "$ROOT/packages.x86_64"

# Static syntax and build cleanup checks.
bash -n "$ROOT/build.sh"
bash -n "$ROOT/airootfs/usr/local/bin/cyber-install"
! grep -Eq '^pacman -Sy([[:space:]]|$)' "$ROOT/build.sh"
grep -q 'assert_no_mounts_in_tree' "$ROOT/build.sh"
grep -Fq 'findmnt -rn --raw -o TARGET' "$ROOT/build.sh"
grep -Fq 'find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +' "$ROOT/build.sh"
! grep -Eq 'rm -rf[^[:space:]]*out' "$ROOT/build.sh"
grep -Fq 'sha256sum -c SHA256SUMS' "$ROOT/build.sh"
grep -Fq 'iso_files=' "$ROOT/build.sh"

echo "CyberOS profile/build tests: PASS"

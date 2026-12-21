# CyberOS Minimal Standalone

Arch Linux based live ISO profile for x86_64. The image profile supports BIOS (Syslinux) and UEFI (systemd-boot) live boot. The installer in this build-only branch is legacy and UEFI-only.

## Included
- Arch Linux base, i3, Alacritty, Xorg and xinit (no display manager)
- Firefox and Thunar
- NetworkManager + iwd
- PipeWire audio stack
- Btrfs tools and zram
- systemd-boot for UEFI and Syslinux for BIOS

## Important installer warning
This PR (#13) focuses on build and output-directory safety. It still inherits the older destructive installer and root auto-login behavior from its base branch. **Do not run the installer or use this branch as a release image.** Review the dependent [PR #14](https://github.com/Dzodah8772/arch-live-builder/pull/14), which replaces the installer safety logic and removes automatic root login/installer launch. Any installer test must use a disposable VirtualBox VM with a disposable virtual disk. Never test on a physical disk.

The installer is UEFI-only. BIOS support in this branch is for live-session boot evaluation, not installation. LUKS, snapshots and Secure Boot are not configured.

## Build on Arch
Install the build dependency, then run:
```bash
sudo pacman -S --needed archiso
cd CyberOS-standalone
./build.sh
```

## Build with Docker
From repository root:
```bash
docker build --pull -t cyberos-builder .
mkdir -p CyberOS-standalone/out
docker run --rm --privileged \
  -v "$PWD/CyberOS-standalone/out:/workspace/out" \
  cyberos-builder
```

The ISO and SHA256SUMS are written to `CyberOS-standalone/out/`.

## VirtualBox validation
Use a disposable VM (2–4 CPUs, 4 GiB RAM, 20 GiB virtual disk, NAT). Check BIOS and UEFI live boot separately. Do not run the legacy installer from this PR.

## Tests
```bash
bash tests/run-tests.sh
```
These are static profile/build checks. They do not prove that the ISO boots or that installation succeeds.

## License
MIT.

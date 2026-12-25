# CyberOS Minimal Standalone

Arch Linux based live ISO profile. The live image advertises BIOS (Syslinux) and UEFI (systemd-boot) boot modes; **the current destructive installer is UEFI-only**. BIOS boot is for live-session evaluation only and installation must not be attempted from BIOS mode.

## Included
- Arch Linux base, i3, Alacritty, Xorg and xinit (no display manager)
- Firefox and Thunar
- NetworkManager + iwd
- PipeWire audio stack (PipeWire, PulseAudio compatibility and WirePlumber)
- Btrfs root filesystem, explicit Btrfs initramfs module, zram and related utilities
- systemd-boot for UEFI installation
- custom whole-disk `cyber-install` installer

LUKS, snapshots and Secure Boot packages are not configured by the current installer.

## Safety notice
The installer repartitions and formats the selected whole disk. It is destructive and must only be tested in a disposable virtual machine with a virtual disk containing no needed data. It refuses to continue if it cannot identify the live boot device, compares block-device major/minor identifiers (including parent devices), rejects mounted/removable targets, and rechecks the target identity before destructive commands. Never use it on a physical disk for testing.

The live image does not auto-login as root and does not launch the installer automatically. Sign in at the console as `cyber` (the live account has no password); the i3 session starts after login. The live user can run only the installer with elevated privileges: `sudo cyber-install`. The sudoers rule does not grant general passwordless root access.

## Build on Arch
```bash
sudo pacman -S --needed archiso
cd CyberOS-standalone
./build.sh
```

## Build with Docker
From repository root (the Dockerfile installs a consistent Arch build environment):
```bash
docker build --pull -t cyberos-builder .
mkdir -p CyberOS-standalone/out
docker run --rm --privileged \
  -v "$PWD/CyberOS-standalone/out:/workspace/out" \
  cyberos-builder
```

The ISO and SHA256SUMS are written to `out/`.

## GitHub Actions artifacts
The `CyberOS ISO` workflow validates the profile, builds the ISO, verifies `SHA256SUMS`, and uploads the ISO plus checksum file as a temporary Actions artifact. Download and verify the checksum before testing. A successful CI build is not proof of a successful VM boot or installation.

## VirtualBox validation
Use a disposable VM (2–4 CPUs, 4 GiB RAM, 20 GiB virtual disk, NAT). Test UEFI installation first. BIOS live boot may be checked separately, but installation is intentionally unsupported in BIOS mode. A successful CI build is not equivalent to a VirtualBox boot/install test.

## Tests
```bash
bash tests/run-tests.sh
```
These are static profile/safety checks. They do not prove that the ISO boots or that installation succeeds; those require a disposable VirtualBox test.

## License
MIT.

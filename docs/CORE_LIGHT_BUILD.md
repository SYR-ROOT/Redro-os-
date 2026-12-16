# Redro OS Core Light

## Platform

- Debian 13 Trixie
- amd64
- XFCE desktop
- LightDM
- NetworkManager
- PipeWire
- Firefox ESR
- Noto fonts

## ISO acceptance target

The build rejects any ISO at or above 1,500,000,000 bytes (1.5 decimal GB). The image uses XZ compression. Essential boot, network, firmware, and security support must not be removed merely to meet the size target.

## Debian security updates

Core Light uses Debian's official Trixie repositories. The security archive is configured as:

`https://security.debian.org/debian-security trixie-security`

The live-build default security-suite mapping is disabled because it generates the obsolete `trixie/updates` path. The correct Trixie security repository is added explicitly.

The installed system includes `unattended-upgrades` and APT periodic settings to refresh package indexes and automatically install Debian Security updates daily. Automatic reboot is disabled. Updates require an internet connection and access to Debian mirrors. Users can also update manually with `sudo apt update && sudo apt upgrade`.

These settings provide ongoing security updates after installation; they do not mean a released ISO updates itself while offline.

## Build and artifacts

Run the **Build Redro OS Core Light ISO** GitHub Actions workflow on branch `core-light/debian-xfce`. A successful run uploads the ISO, SHA-256 checksum, and build report as a 14-day workflow artifact.

A successful build alone does not establish hardware compatibility. Test BIOS/UEFI boot, installer, networking, audio, graphics, storage, and package updates before publishing a stable release.

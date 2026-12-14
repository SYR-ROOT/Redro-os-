# Redro OS Core ISO build

This build profile targets Fedora Linux 45 with KDE Plasma.

## Automated build

The GitHub Actions workflow `.github/workflows/build-core-iso.yml` runs on pushes to the Core build branch and can also be started manually from the Actions tab.

The workflow uses a privileged Fedora container on a GitHub-hosted Ubuntu runner. The resulting ISO and build report are uploaded as a workflow artifact.

## Local prerequisites

- A Fedora 45 build environment
- Root privileges
- Internet access to Fedora repositories
- At least 35 GB of free disk space recommended

Run:

```bash
sudo bash build/core/build-iso.sh
```

The script writes the ISO and `BUILD-REPORT.txt` to `/results`.

## First-build scope

This is an initial live-image engineering profile, not a release-certified installer. It must be boot-tested in both UEFI and BIOS virtual machines where supported, and checked for desktop login, networking, audio, display, storage, package updates, and installer behavior.

The current profile intentionally does not claim complete Redro branding or verified image-asset integration. User-supplied artwork must be reviewed against `docs/WALLPAPER_POLICY.md` before being enabled as default wallpaper. Original files are preserved.

## ISO size

The script records exact bytes and SHA-256. The 1.70 GB target is measured, not guaranteed. An oversized ISO is retained for engineering review rather than removing essential firmware, drivers, security updates, or desktop functionality.

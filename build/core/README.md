# Redro OS Core ISO build

This build profile targets Fedora Linux 45 with KDE Plasma.

## Automated build

The GitHub Actions workflow `.github/workflows/build-core-iso.yml` runs on pushes to the Core build branch and the engineering branch, and can also be started manually from the Actions tab.

The workflow uses a privileged Fedora container on a GitHub-hosted Ubuntu runner. The resulting ISO and build report are uploaded as a workflow artifact when the build produces them.

## Local prerequisites

- A Fedora 45 build environment
- Root privileges
- Internet access to Fedora repositories
- At least 35 GB of free disk space recommended

Run:

```bash
sudo bash build/core/build-iso.sh
```

The script writes ISO files and `BUILD-REPORT.txt` to `/results/iso-output`.

## First-build scope

This is an initial live-image engineering profile, not a release-certified installer. It must be boot-tested in both UEFI and BIOS virtual machines where supported, and checked for desktop login, networking, audio, display, storage, package updates, and installer behavior.

The current kickstart integrates the supplied Redro logo and wallpapers into the image. The first wallpaper is configured as the Plasma desktop background; the other supplied artwork is retained in the image for review.

## Test credentials and release security

The current engineering kickstart creates a preconfigured live user for controlled testing. These credentials are temporary test credentials and must be replaced with a first-boot account-creation flow or unique credentials before any public or general-purpose release. Do not reuse the engineering password on personal systems.

## ISO size

The script records exact bytes and SHA-256. The 1.70 GB target is measured, not guaranteed. An oversized ISO is retained for engineering review rather than removing essential firmware, drivers, security updates, or desktop functionality.

## Included system components

The current Core profile contains:

- Fedora Linux 45 with KDE Plasma
- SDDM display manager and automatic sign-in to the temporary Redro live desktop
- Firefox, Dolphin, Konsole, Kate, Ark, and Spectacle
- KDE Discover for graphical application and system updates
- Anaconda graphical and text installers
- NetworkManager with Wi-Fi support
- Firewalld, SELinux enforcing policy, and the Fedora kernel
- Redro logo and supplied desktop artwork

This is a focused Core desktop profile. It does not currently promise an office suite, proprietary media codecs, or third-party application stores.

## Live session and installed user

The `redro` account is a convenience account for the live environment. It signs in automatically and has administrative access for live-session testing. It has no preset password. Do not treat the live session as a secured multi-user installation. The installed system must be tested to confirm that Anaconda creates the intended permanent user and that the temporary live account and its live-session privilege policy are not carried into the installed system.

## Updates without intentionally removing personal files

After installation, use **KDE Discover → Updates → Update All** or run `sudo dnf upgrade --refresh` from a terminal. These are normal package-update operations; they do not repartition or format disks and are not intended to delete files in the user's home directory. Review any package-removal prompt before accepting it.

Before major version upgrades, reinstallations, partition changes, or disk repairs, make a separate backup of personal files. Never choose an installer option that erases or reformats a partition containing data you need. A live-session file saved only inside the live environment is temporary and may disappear after shutdown; copy it to an external drive or another persistent location.

The build kickstart contains partitioning instructions for constructing the image. The real installer storage screen must still be checked in a virtual machine before release to confirm that disk selection and formatting are explicit and do not happen automatically.

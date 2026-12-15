# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45 desktop profile using KDE Plasma. Fedora provides the kernel, system services, package manager, security framework, and upstream repositories. Redro provides the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Build contents

The Kickstart profile selects KDE Plasma, SDDM, Anaconda, Firefox, Dolphin, Konsole, Kate, Ark, Spectacle, Discover, NetworkManager/Wi-Fi, Firewalld, SELinux, kernel and bootloader packages, recovery tools, English and Arabic locale/font coverage, and Redro artwork. It avoids the broad `@kde-desktop-environment` group. The build extracts `/LiveOS/squashfs.img` from the completed ISO, mounts the direct SquashFS root read-only, and records the target RPM manifest and installed sizes.

## Live session security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless sudo through the wheel group. This is a convenience configuration for a disposable live session only. It is not an acceptable permanent installed-system security model.

Before release, prove in a disposable VM that Anaconda creates a separate permanent user and that the empty live password, automatic sign-in, and passwordless sudo are not copied into the installed system.

## Build workflow

The workflow is `.github/workflows/build-core-iso.yml`. It builds Fedora 45 in a privileged Podman container on a GitHub-hosted Ubuntu runner. The workflow can be run manually or by pushes to its configured branches and paths. Review the current workflow before triggering builds.

The build script writes the ISO and build report under `/results/iso-output`. It stores validation reports, the target RPM inventory, tool versions, and Lorax logs under `/results`. The RPM inventory helper runs before size validation so an oversized candidate still yields package-size evidence.

## Current build status

Build #35: https://github.com/mhamedshasho/Redro-os-/actions/runs/49636631999

- Exact size: 2,239,905,792 bytes (2.239910 decimal GB); strict ceiling: below 2,000,000,000 bytes.
- SHA-256: `9fb7ea42d0263bda32ce8d83ec2ef9c1937cba80cb8a8bfbce58715f744d15ed`.
- The target inventory helper captured 1,378 RPMs from the ISO’s read-only SquashFS root. Their RPM-reported installed-size sum is 4,629,153,882 bytes.
- The scripted ISO filesystem, kernel, initramfs, required EFI loader, and BIOS/UEFI catalog checks passed. The only recorded validator failure was the ISO size.
- No size-compliant candidate exists yet. VM boot, installer, and hardware tests remain unperformed.

## Run #36 package-profile trial

Run #36, ID `49652014357`, is in progress on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. The controlled build excludes Qt WebEngine, Qt PDF, Qt WebView, KAccounts providers, and signon-ui as one optional embedded-web/PDF and web-login dependency closure. Run #35 reports 303.74 MiB of installed RPM payload across those packages, not a predicted ISO saving. Firefox, Discover, PackageKit, and DNF5 updates remain selected. The trial removes Qt-embedded web content, Qt PDF APIs, and KDE web-based account sign-in. The hosted Fedora build must confirm dependency resolution and measure the final ISO size.

## Installer and storage safety

The Kickstart contains `zerombr`, `clearpart --all --initlabel`, and explicit partition directives for the livemedia-creator build target. These directives are not proof that the generated user-facing Anaconda flow is safe. Test the actual installer only against a newly created disposable VM disk. Inspect the target-disk selection and storage summary. Never test on a real disk or any disk containing important data.

## Validation requirements

- ISO size strictly below 2,000,000,000 bytes.
- Exact byte size and SHA-256 recorded.
- ISO contains kernel, initramfs, and required UEFI boot files.
- UEFI boot tested; legacy BIOS tested if supported.
- KDE desktop, display, input, audio, networking, Wi-Fi, browser, file manager, terminal, settings, and core apps tested.
- Anaconda installation to disposable virtual disk tested.
- Permanent user, password, sudo, SELinux, firewall, reboot, and updates verified.
- No release claim until evidence is recorded.

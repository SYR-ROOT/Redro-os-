# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45 desktop profile using KDE Plasma. Fedora provides the kernel, system services, package manager, security framework, and upstream repositories. Redro provides the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Build contents

The Kickstart profile selects KDE Plasma, SDDM, Anaconda, Firefox, Dolphin, Konsole, Kate, Ark, Spectacle, Discover, NetworkManager/Wi-Fi, Firewalld, SELinux, kernel and bootloader packages, recovery tools, English and Arabic locale/font coverage, and Redro artwork. It avoids the broad `@kde-desktop-environment` group. The build extracts `/LiveOS/squashfs.img` from the completed ISO, mounts the direct SquashFS root read-only, and records the target RPM manifest, exact package names, and installed sizes.

## Live session security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless sudo through the wheel group. This is a convenience configuration for a disposable live session only. It is not an acceptable permanent installed-system security model.

Before release, prove in a disposable VM that Anaconda creates a separate permanent user and that the empty live password, automatic sign-in, and passwordless sudo are not copied into the installed system.

## Build workflow

The workflow is `.github/workflows/build-core-iso.yml`. It builds Fedora 45 in a privileged Podman container on a GitHub-hosted Ubuntu runner. The workflow can be run manually or by pushes to its configured branches and paths. Review the current workflow before triggering builds.

The build script writes the ISO and build report under `/results/iso-output`. It stores validation reports, the target RPM inventory, tool versions, and Lorax logs under `/results`. The RPM inventory helper runs before size validation so an oversized candidate still yields package-size evidence.

## Current build status

Run #38, ID `49660890842`, used commit `c8d256d1fb83ba2fca1807b3161da328a8ec45b1`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49660890842

- Exact size: 2,024,767,488 bytes; the strict ceiling is below 2,000,000,000 bytes. Run #38 missed by 24,767,488 bytes.
- SHA-256: `1601f245344dd7cbf13237e008e4ed91ccf299223f367fba298e861349140069`.
- The target SquashFS inventory contains 1,079 RPMs with 3,971,670,728 RPM-reported installed bytes. Compared with Run #37, 299 packages and 657,483,154 installed bytes were removed.
- The ISO contains the kernel, initramfs, `EFI/BOOT/BOOTX64.EFI`, and `EFI/BOOT/grubx64.efi`. The El Torito catalog has BIOS and UEFI entries. The explicit ISO validation failure was the size gate.
- A later exact-name audit found that Run #38 omitted `linux-firmware`; the package `linux-firmware-whence` incorrectly satisfied the prefix-based audit. The original audit PASS is a false positive and is not valid firmware evidence.
- Diagnostics artifact: https://github.com/mhamedshasho/Redro-os-/actions/runs/49660890842/artifacts/16937741219. The ISO was not published. VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Next controlled trial: exact firmware and package-name audit

The next Kickstart explicitly retains `linux-firmware` after weak-dependency filtering. It excludes the redundant static `google-noto-sans-fonts` package while keeping variable Noto Sans, Arabic Sans, Naskh, and emoji fonts. Discover, AppStream, Firefox Arabic langpacks, Orca, speech support, networking, audio, drivers, security, installer, and boot packages remain selected.

The inventory now captures a separate exact RPM package-name list. The protected-package checker uses full-line equality, and a regression test confirms that `linux-firmware-whence` cannot satisfy `linux-firmware`. Local Bash syntax, exact-name audit, inventory capture, package-profile, and `git diff --check` tests pass. The next hosted build must confirm package resolution, measured image size, and the corrected target package audit. No ISO candidate has passed the size gate, and VM/installer validation remains open.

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

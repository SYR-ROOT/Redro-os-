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

Run #39, ID `49665072897`, used commit `a6ea20cddf9015d37beb71ba16baa0791e1cd22f`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49665072897

- The build failed during Anaconda software selection, before package installation, ISO composition, RPM inventory capture, or size validation.
- The trial excluded `google-noto-sans-fonts`, but Fedora's `kde-settings-plasma` requires it. Plasma could not resolve without this hard dependency. Keep the package.
- Diagnostics artifact `16938861641`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49665072897/artifacts/16938861641. Run #39 produced no ISO, checksum, or target package manifest.
- The last composed image remains Run #38: 2,024,767,488 bytes, SHA-256 `1601f245344dd7cbf13237e008e4ed91ccf299223f367fba298e861349140069`. It missed the strict ceiling by 24,767,488 bytes.
- Run #38's target inventory contained 1,079 RPMs and 3,971,670,728 installed bytes. A later exact-name audit found `linux-firmware` missing; `linux-firmware-whence` had falsely satisfied the earlier prefix-based check.
- Run #38 artifact `16937741219`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49660890842/artifacts/16937741219. Neither run produced a release ISO. VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Next controlled trial: retain KDE fonts and remove optional Qt PDF

The next Kickstart keeps `google-noto-sans-fonts` because KDE settings require it, and it explicitly retains `linux-firmware`. It excludes optional `qt6-qtpdf` while preserving the required Discover `qt6-qtwebview` and `qt6-qtwebengine` components. The current inventory reports 26,077,611 installed bytes for Qt PDF. This build will test whether the exclusion resolves and measure the compressed ISO delta.

The inventory captures a separate exact RPM package-name list. The protected-package checker uses full-line equality, and a regression test confirms that `linux-firmware-whence` cannot satisfy `linux-firmware`. Local Bash syntax, exact-name audit, inventory capture, package-profile, and `git diff --check` tests pass. The next hosted build must confirm package resolution, measured image size, and the corrected target package audit. No ISO candidate has passed the size gate, and VM/installer validation remains open.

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

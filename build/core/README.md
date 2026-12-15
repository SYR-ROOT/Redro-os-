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

Run #40, ID `49666947023`, used commit `d6a5c207ea93774d1311b0b4a8db161adc89925f`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49666947023

- The build failed during Anaconda software selection, before package installation, ISO composition, target RPM inventory capture, or size validation.
- The trial excluded `qt6-qtpdf`. Fedora 45's `qt6-qtwebengine` requires the exact-version Qt PDF package; without it, `qt6-qtwebview` and Discover cannot resolve. Run #41 explicitly retains and audits Qt PDF.
- Diagnostics artifact `16940995419`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49666947023/artifacts/16940995419. Run #40 produced no ISO, checksum, or target package manifest.
- The last composed image remains Run #38: 2,024,767,488 bytes, SHA-256 `1601f245344dd7cbf13237e008e4ed91ccf299223f367fba298e861349140069`. It missed the strict ceiling by 24,767,488 bytes.
- Run #38's target inventory contained 1,079 RPMs and 3,971,670,728 installed bytes. A later exact-name audit found `linux-firmware` missing; `linux-firmware-whence` had falsely satisfied the earlier prefix-based check.
- Run #38 artifact `16937741219`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49660890842/artifacts/16937741219. Neither run produced a release ISO. VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Next controlled trial: preserve dependencies and tune SquashFS compression

Run #41 restores `qt6-qtpdf` as a protected dependency while preserving `google-noto-sans-fonts`, `linux-firmware`, `qt6-qtwebview`, `qt6-qtwebengine`, and Discover. The build passes Lorax's supported XZ arguments `-b 1M -Xdict-size 1M -no-recovery`; because custom compression args are passed, Lorax's default x86 BCJ filter is not added. Fedora's [SquashFS optimization proposal](https://fedoraproject.org/wiki/Changes/OptimizeSquashFS) reports a 142 MiB reduction on its test media for the 1 MiB block configuration, but the actual Redro ISO must be measured and boot-tested.

The inventory captures a separate exact RPM package-name list and now records `unsquashfs -s` output. The build checks that the actual runtime uses XZ and 1,048,576-byte SquashFS blocks. Local Run #41 checks pass: Bash syntax, ShellCheck, Fedora `ksvalidator`, package-profile and exact-name audits, inventory/SquashFS and ISO regression suites, workflow YAML parsing, compression-argument parsing, and `git diff --check`. The hosted run must confirm package resolution, exact protected-package presence, exact ISO size, checksum, and compression settings. No ISO candidate has passed the size gate, and VM/installer validation remains open.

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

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

Run #37, ID `49656040520`, used commit `4b726a33585d9008622690e8640ec3de809742d8`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49656040520

- Exact size: 2,242,019,328 bytes; strict ceiling: below 2,000,000,000 bytes.
- SHA-256: `c490225ba745a1721a6060d5c117a8aa6770e8b7e4ab2ed7d2451e1c54db6ec0`.
- The target SquashFS inventory contains 1,378 RPMs with 4,629,153,882 RPM-reported installed bytes. Both package manifest files are byte-identical to Run #35.
- The ISO file list contains the kernel, initramfs, `EFI/BOOT/BOOTX64.EFI`, and `EFI/BOOT/grubx64.efi`. The El Torito catalog contains BIOS and UEFI entries. The only explicit validator failure is the size gate.
- Run #37 is 2,113,536 bytes larger than Run #35. Its SquashFS grew by the same amount, so the English/Arabic translation filter produced no net ISO reduction. The image remains 242,019,328 bytes above the rejected threshold.
- Diagnostics artifact: https://github.com/mhamedshasho/Redro-os-/actions/runs/49656040520/artifacts/16936300011. No ISO was published. VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Next controlled trial: exclude weak dependencies

The next profile adds `%packages --exclude-weakdeps` alongside the English/Arabic translation filter. It explicitly retains Discover and AppStream data, Firefox and Arabic langpacks, Orca and speech support, firmware and drivers, network/audio, installer, security, and recovery tools. The live keyboard configuration selects `us` and `ara`, toggled with Alt+Shift.

A post-build audit now checks the target RPM manifest for the protected applications and capabilities. Local Bash syntax, ShellCheck, Fedora 45 Kickstart validation, package-profile and target-inventory regression tests, ISO-validator regressions, workflow YAML parsing, and `git diff --check` pass. The hosted build will determine the size change and whether all required packages resolve. No result is available yet.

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

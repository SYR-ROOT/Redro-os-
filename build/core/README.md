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

Run #41, ID `49669919156`, used commit `bba385731c3b87973041b0c200a924ff5a802dfa`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49669919156

- Fedora package selection, installation, and ISO composition completed. The post-build inventory capture failed and the ISO exceeded the strict size ceiling; no ISO release artifact was published.
- ISO: 2,037,723,136 bytes, SHA-256 `89bf1d95c21852d07988d2147d4833b814ad404a45ddda8e4c65a664f4671196`; it is 37,723,136 bytes over the 2,000,000,000-byte ceiling. At least 37,723,137 bytes must be removed to pass.
- The inventory check falsely rejected `unsquashfs` output because it expected `Block size 1048576 bytes`. Run #41's build log confirms the actual runtime was created with XZ, `-b 1M`, a 1 MiB dictionary, and `-no-recovery`; it reports data block size 1048576. The report itself was not preserved because copying occurred after the check.
- Diagnostics artifact `16941491475`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49669919156/artifacts/16941491475. The target RPM manifest was not captured; Run #38 remains the latest exact-name inventory, with the later-found firmware omission caveat.
- The last composed image remains Run #38: 2,024,767,488 bytes, SHA-256 `1601f245344dd7cbf13237e008e4ed91ccf299223f367fba298e861349140069`. It missed the strict ceiling by 24,767,488 bytes.
- Run #38's target inventory contained 1,079 RPMs and 3,971,670,728 installed bytes. A later exact-name audit found `linux-firmware` missing; `linux-firmware-whence` had falsely satisfied the earlier prefix-based check.
- Run #38 artifact `16937741219`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49660890842/artifacts/16937741219. Neither run produced a release ISO. VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Next controlled trial: correct inventory capture and reduce image size

Run #42 will preserve the superblock report before checks and accept the standard `unsquashfs` `Block size 1048576` line with or without a trailing unit. The package trial omits `firefox-langpacks`, a single Fedora bundle measuring 50,702,698 installed bytes in Run #38 and containing all Firefox translations including Arabic; Firefox itself remains installed. Fedora's Firefox RPM does not declare this bundle as a hard dependency. The tradeoff is that Firefox's Arabic interface is not preinstalled, but users can add the official package after installation; Arabic system locale, keyboard, and fonts remain. Measure the actual ISO delta; at least 37,723,137 bytes must be removed.

Run #41's local checks passed. Run #42's Bash syntax, ShellCheck, Fedora `ksvalidator`, package-profile and exact-name audits, inventory fixtures (including format mismatch and `unsquashfs` command failure), ISO validator, workflow YAML, and `git diff --check` also pass locally. The hosted Run #42 has not yet run. No ISO candidate has passed the size gate, and VM/installer validation remains open.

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

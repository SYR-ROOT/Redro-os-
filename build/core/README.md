# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45 desktop profile using KDE Plasma. Fedora provides the kernel, system services, package manager, security framework, and upstream repositories. Redro provides the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Build contents

The Kickstart profile selects KDE Plasma, SDDM, Anaconda, Falkon, Dolphin, Konsole, Kate, Ark, Spectacle, Discover, NetworkManager/Wi-Fi, Firewalld, SELinux, kernel and bootloader packages, recovery tools, English and Arabic locale/font coverage, and Redro artwork. Falkon uses QtWebEngine, which is already present for Discover. Firefox is not preinstalled to reduce the live image, but remains installable from Fedora's official repositories. The profile avoids the broad `@kde-desktop-environment` group. The build extracts `/LiveOS/squashfs.img` from the completed ISO, mounts the direct SquashFS root read-only, and records the target RPM manifest, exact package names, and installed sizes.

## Live session security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless sudo through the wheel group. This is a convenience configuration for a disposable live session only. It is not an acceptable permanent installed-system security model.

Before release, prove in a disposable VM that Anaconda creates a separate permanent user and that the empty live password, automatic sign-in, and passwordless sudo are not copied into the installed system.

## Build workflow

The workflow is `.github/workflows/build-core-iso.yml`. It builds Fedora 45 in a privileged Podman container on a GitHub-hosted Ubuntu runner. The workflow can be run manually or by pushes to its configured branches and paths. Review the current workflow before triggering builds.

The build script writes the ISO and build report under `/results/iso-output`. It stores validation reports, the target RPM inventory, tool versions, and Lorax logs under `/results`. The RPM inventory helper runs before size validation so an oversized candidate still yields package-size evidence.

## Current build status

Run #42, ID `49673155160`, used commit `a6ebd2449fb4f02aabc3820099cfa6a75d1b3da0`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49673155160

- Fedora package selection, ISO composition, exact target RPM inventory, and SquashFS superblock capture completed. The only reported validator failure was the strict ISO size gate; no release ISO was published.
- ISO: 2,037,264,384 bytes, SHA-256 `dac63a644881ca62ec879b5771ec02035ae987260753c696e22f4fc153b8dc5b`; it is 37,264,384 bytes over the 2,000,000,000-byte ceiling. At least 37,264,385 bytes must be removed to pass.
- The target runtime contains 1,079 RPMs totaling 3,958,346,974 RPM-reported installed bytes. The SquashFS payload is 1,748,976,409 bytes, XZ-compressed with 1,048,576-byte blocks. The exact-name protected-package audit passed. ISO reports show BIOS and UEFI El Torito entries, kernel/initramfs, and required EFI loaders.
- Run #42's profile omitted `firefox-langpacks`, but the ISO remained oversized; its total size was only 458,752 bytes lower than Run #41. The next controlled trial replaces Firefox with Falkon rather than removing browser access. Fedora's official Falkon metadata lists `qt6-qtwebengine` as a dependency, already present for Discover.
- Diagnostics artifact `16941579907`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49673155160/artifacts/16941579907. Full logs and extracted reports are retained at `/home/ubuntu/redro-evidence/run42-job.log` and `/home/ubuntu/redro-evidence/run42-artifacts/`. No ISO has passed the size gate; VM boot, installer, and hardware tests remain unperformed.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Run #43 controlled browser-size trial

Run #43 removes Firefox and its locale bundle from the live profile and installs Fedora's official Falkon browser instead. Falkon declares `qt6-qtwebengine` as a dependency, which is already installed for Discover; the build must still measure the actual incremental package closure and ISO size. Firefox remains available through the official Fedora repositories and graphical Discover. No Arabic system locale, keyboard, font, accessibility, graphics, firmware, security, installer, network/audio, or boot packages are removed. Fedora's package page: https://packages.fedoraproject.org/pkgs/falkon/falkon/fedora-45.html.

Run #42's Bash syntax, ShellCheck, Fedora `ksvalidator`, package-profile and exact-name audits, inventory fixtures (including `unsquashfs` format mismatch and inspection failure), ISO validator, workflow YAML, and `git diff --check` passed locally. The Run #42 target manifest and superblock report were captured in hosted CI. No ISO candidate has passed the size gate; VM/installer validation remains open.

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

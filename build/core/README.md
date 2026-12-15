# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45 desktop profile using KDE Plasma. Fedora provides the kernel, system services, package manager, security framework, and upstream repositories. Redro provides the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Build contents

The current Kickstart profile includes KDE Plasma, SDDM, Anaconda, Firefox, Dolphin, Konsole, Kate, Ark, Spectacle, KDE Discover, NetworkManager/Wi-Fi, Firewalld, SELinux, kernel and bootloader packages, and Redro artwork. The profile currently uses the broad `@kde-desktop-environment` package group; inspect its expansion and installed RPM manifest before optimizing image size.

## Live session security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless sudo through the wheel group. This is a convenience configuration for a disposable live session only. It is not an acceptable permanent installed-system security model.

Before release, prove in a disposable VM that Anaconda creates a separate permanent user and that the empty live password, automatic sign-in, and passwordless sudo are not copied into the installed system.

## Build workflow

The workflow is `.github/workflows/build-core-iso.yml`. It builds Fedora 45 in a privileged Podman container on a GitHub-hosted Ubuntu runner. The workflow can be run manually or by pushes to its configured branches and paths. Review the current workflow before triggering builds.

The build script writes the ISO and build report under `/results/iso-output`; diagnostics are under `/results`.

## Current verified status

Build #31: https://github.com/mhamedshasho/Redro-os-/actions/runs/49550321924

- Lorax generated a top-level `boot.iso` using the `--iso-only` output path.
- Exact size: 4,285,315,072 bytes (4.285 GB decimal).
- SHA-256: `59e19124ca12340c3a3f8c84ead1d78d9d0d69af3933a99980ccfa9e09fa2367`.
- The old 1.70 GB target was not met.
- The job exited with code 5 after writing the build report. Inspect diagnostics artifact 16887420581 and isolate the exact failing validation command.
- No successful ISO artifact, VM boot test, installer test, or hardware test exists.

The current release ceiling is **strictly below 2,000,000,000 bytes** (decimal 2 GB), implemented in PR #2 but not yet integrated with the output-path fix in PR #5. The PR #5 script still uses an old 1.70 GB threshold. Reconcile both implementations: preserve `--iso-only`, detailed Lorax logs, build-context metadata, strict 2 GB failure behavior, and mandatory UEFI file validation.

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

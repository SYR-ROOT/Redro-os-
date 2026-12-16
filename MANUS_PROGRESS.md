# Redro OS progress handoff

Last updated: 2026-12-16 03:19 +03:00

## Mission and branch layout

Redro OS Core is Fedora 45 with KDE Plasma. Its size milestone is an ISO strictly below 2,000,000,000 bytes with exact size, checksum, package inventory, and structural validation recorded. Core Light is a separate Debian XFCE edition and follows Core testing.

The active Core engineering branch is `work/core-iso-build`. Do not build from `main`; this file is the durable handoff. The latest Core commit is `b8d751c25ebf61019842d8bddda205330216e190` (`test(core): add isolated QEMU live boot gate`).

## Core size milestone: Run #43 passed

Run #43 completed on build commit `78a3ef5bccc5d16583761c483e69e6b1678cde22`. The Fedora package transaction, ISO composition, exact target RPM inventory, SquashFS report, and automated ISO validation all completed successfully.

- Actions run: [49676586738](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738)
- Verified ISO artifact: [redro-os-core-iso-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16943034187)
- Diagnostics artifact: [redro-os-core-diagnostics-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16942464934)
- ISO size: `1,941,565,440` bytes, which is `58,434,560` bytes below the strict maximum.
- SHA-256: `d385b5a7ec94773fc2b8bf165b97725870f62c36d7150b2d2dfac10d3b3d54a2`.
- Structural validation passed for the ISO filesystem, size, kernel/initramfs, BIOS/UEFI boot entries, and UEFI loader.
- Target inventory: 1,077 RPMs and 3,658,125,247 RPM-reported installed bytes. Exact-name required-package checks passed. SquashFS is 1,653,279,080 bytes, XZ, with 1,048,576-byte blocks.
- Replacing Firefox with Falkon reduced the ISO by 95,698,944 bytes versus Run #42 while retaining a preinstalled browser. Firefox remains available from Fedora repositories and Discover.

The automated ISO checks are not a VM boot test. The build report marks booting and installation as not performed. Do not mark Core release-ready until its VM and installer gates have evidence.

## QEMU live-boot gate: preflight failed before boot

Added `build/core/qemu-live-boot-smoke.py` on `work/core-iso-build` and the manual workflow `.github/workflows/test-core-iso-qemu.yml` on `main`. The workflow verifies Run #43's successful build commit and artifact ID, downloads the ISO, then boots it once with legacy BIOS and once with UEFI on an x86_64 GitHub-hosted runner. Each VM has a read-only ISO, no guest hard disk, and no network interface. UEFI uses a fresh disposable OVMF variables file. The test requires OCR to find “Redro OS” in the guest screenshot and uploads screenshots and logs on success or failure.

Local checks passed: Python compile, QEMU monitor-protocol mock, OCR-marker checks, GitHub Actions YAML parsing, all existing Core shell regression tests, and `git diff --check`. The first dispatch attempt was rejected during workflow parsing with `Unrecognized named-value: 'runner'` because `runner.temp` was used in job-level environment variables; no job started. After moving temporary paths to step/runtime scope, [QEMU run 49680983907](https://github.com/mhamedshasho/Redro-os-/actions/runs/49680983907) validated the source run and artifact and downloaded the ISO successfully. It then failed in `Check ISO size and SHA-256` with exit code 1. Both QEMU boot steps were skipped, so this is not a VM boot result. The original search used `-maxdepth 1`; the ISO may be nested under `iso-output/` because of the build artifact's relative directory structure. The preflight now lists files recursively and records actual and expected byte size/SHA-256 before any comparison. This fix was validated (workflow YAML, all embedded Bash blocks, recursive search assertion, and `git diff --check`) and pushed to `main` as commit `119b4904dcfd2fc64b753f076c0b54ed14085194`. Replacement [QEMU run 49682100784](https://github.com/mhamedshasho/Redro-os-/actions/runs/49682100784) was dispatched against that exact commit at 03:18 +03; it was queued initially and was `in_progress` when refreshed at 03:19 +03. No preflight or VM result is yet available. Full first-run log: `/home/ubuntu/redro-evidence/qemu-run43/job.log`.

Cross-run artifact downloads use `repository`, `run-id`, and `github-token` as documented by the official [actions/download-artifact](https://github.com/actions/download-artifact) project.

This gate tests live graphical startup only. It does not validate audio, network, apps, installer, installed-user security, or physical hardware.

## Next actions

1. Monitor QEMU run 49682100784. Inspect its recursive preflight report; if ISO size and SHA-256 match Run #43, review BIOS/UEFI screenshots and logs before recording any boot result.
2. If live desktop boot passes, run separate usability checks for KDE applications, display/input, audio, and networking.
3. Test Anaconda only with a newly created disposable qcow2 disk. Inspect the target and storage summary; never expose a real or host disk. Verify permanent-user password/sudo, SELinux, firewall, reboot, and updates.
4. Record every VM result here as soon as it completes. Keep boot, install, security, hardware, and release gates open until direct evidence exists.
5. After Core testing, continue Core Light on `core-light/debian-xfce`. I fetched the branch at `483479a25310dde888b23c4fb76c1c04eb170481`; it contains README/docs only and no Debian build scripts, installer profile, CI workflow, or ISO. Its README sets a stricter ISO target of `<1,700,000,000` bytes. Preserve that target unless project requirements are reconciled, and keep Debian/Fedora build definitions separate.
6. The current Manus sandbox is ARM64 without `/dev/kvm` or QEMU. The new test uses an authorized x86_64 hosted runner.

## Earlier size trial

Run #42 (`49673155160`) produced a structurally inspected but oversized ISO: 2,037,264,384 bytes, SHA-256 `dac63a644881ca62ec879b5771ec02035ae987260753c696e22f4fc153b8dc5b`. Omitting Firefox's language pack did not close the size gap. Replacing Firefox with Falkon in Run #43 reduced the image enough to pass while preserving a browser.

## Update rule

Whenever a build, code change, test, or milestone finishes, update this file with the exact result and next action. State clearly whether evidence comes from a real build, static test, ISO inspection, or VM run. Do not mark boot, installation, security, hardware, or release gates as passed without direct evidence.

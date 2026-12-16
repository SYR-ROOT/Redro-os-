# Redro OS progress handoff

Last updated: 2026-12-16 05:09 +03:00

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

## QEMU live-boot gate: Run #43 failed on BIOS and UEFI; media-check root cause confirmed

The manual workflow `.github/workflows/test-core-iso-qemu.yml` on `main` validates the source build and exact ISO identity, then boots with legacy BIOS and UEFI on an x86_64 GitHub-hosted runner. Each VM has a read-only ISO, no guest hard disk, and no network interface; UEFI uses disposable OVMF variables. The smoke test requires the configured wallpaper slogan, not GRUB text, to pass. The latest Run #43 attempt failed in both firmware modes; the finding and repair are recorded in the latest execution update below.

Local checks passed for Python compile, QMP mock, OCR-marker tests, workflow YAML and embedded Bash syntax, Core shell regression tests, and `git diff --check`. The first attempt failed before boot because job-level `runner.temp` was invalid; run [49680983907](https://github.com/mhamedshasho/Redro-os-/actions/runs/49680983907) then reached the preflight but failed its top-level-only ISO search. The corrected recursive preflight was pushed to `main` as `119b4904dcfd2fc64b753f076c0b54ed14085194` and follow-up [run 49682100784](https://github.com/mhamedshasho/Redro-os-/actions/runs/49682100784) completed. It found `iso-output/boot.iso` at exactly 1,941,565,440 bytes with the expected SHA-256 `d385b5a7ec94773fc2b8bf165b97725870f62c36d7150b2d2dfac10d3b3d54a2`.

Important test defect: although both QEMU steps returned `PASS`, their screenshots are not the KDE desktop. The BIOS image shows only `Booting 'Test this media & start Redro OS Core 45'` on a black screen; the UEFI image is visibly the GRUB 2.12 menu. OCR accepted any text containing “Redro” and “OS”, so it produced false positives from bootloader text. The successful Actions status is not evidence of a live desktop. Evidence artifact [redro-core-qemu-run43-49682100784, ID 16945703353](https://github.com/mhamedshasho/Redro-os-/actions/runs/49682100784/artifacts/16945703353); local log/screenshots/reports: `/home/ubuntu/redro-evidence/qemu-run43/run49682100784.log` and `/home/ubuntu/redro-evidence/qemu-run43/run49682100784-artifacts/`.

Corrective test code was committed and pushed to `work/core-iso-build` as `9bbc3934236ae4e52041e116d98f402834ed073d`. It requires the configured wallpaper's `Redro OS` branding plus its `Simple`/`Powerful` tagline, normalizes OCR's `0S`/`OS` confusion, detects GRUB, and sends `Home` then `Enter` to select the first live entry. It polls every 3 seconds early in boot (then every 10 seconds) within the 20-minute limit and records final stage, screenshot/OCR, and key/menu status. Seven Python regression tests passed. The corrected [QEMU run 49684016606](https://github.com/mhamedshasho/Redro-os-/actions/runs/49684016606) passed tests/preflight and rechecked the identical Run #43 ISO (1,941,565,440 bytes; expected SHA-256). BIOS failed after its 1,200-second timeout; UEFI was skipped by Actions after the BIOS step failed. The result reports no menu detection or keys sent. Last OCR shows initrd startup and `checkisomd5@...REDRO_OS_CORE.service` failed, then “Media check failed”; no desktop evidence exists. This indicates the BIOS's two-row menu lacks the `GRUB version` banner used by the detector, so the selected `Test this media` path ran.

Second correction committed and pushed to `work/core-iso-build` as `c9fe94362fdf68d687c4a47fcf6d4f742b2e2965`: menu recognition finds the separate `Start Redro OS Core` and `Test this media` rows without requiring GRUB branding, ignores selection punctuation, saves the menu frame, and sends Home+Enter. Eight Python detector/key tests, compilation, all four Core shell regression suites, workflow YAML with both-firmware `continue-on-error` and a final outcome gate, embedded Bash, and `git diff --check` passed. The updated workflow and handoff were pushed to `main` as `99ef4d99f333beda67d46eef38117b75d0dd6312`. [QEMU run 49688096375](https://github.com/mhamedshasho/Redro-os-/actions/runs/49688096375) completed failure after running both modes; both verify the same Run #43 artifact size/hash. BIOS did not detect a menu, and the final screenshot is initrd output showing the `checkisomd5@...REDRO_OS_CORE.service` failure, “Media check failed”, and “do not recommend using this medium”. Thus BIOS is auto-entering the test-media path, or the intended “Start” path is not being selected. UEFI did detect its menu, saved the frame showing “Test this media” highlighted, sent Home+Enter, and shifted highlight to “Start Redro OS Core 45”; however, for the full 1,200 seconds the VGA output stayed blank and OCR was empty. Both result reports are FAIL and the overall gate correctly failed. Artifact ID `16952297940`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49688096375/artifacts/16952297940. Local evidence: `/home/ubuntu/redro-evidence/qemu-run43/run49688096375/` (artifact download needed one retry after transient blob-storage TLS timeout).

Cross-run artifact downloads use `repository`, `run-id`, and `github-token` as documented by the official [actions/download-artifact](https://github.com/actions/download-artifact) project.

This gate tests live graphical startup only. It does not validate audio, network, apps, installer, installed-user security, or physical hardware.

## Next actions

1. Inspect the exact Run #43 BIOS/UEFI boot configuration and media-check/console messages before trying another 20-minute VM run. BIOS needs a controlled way to select the first entry; UEFI selection succeeds but the display remains blank for 20 minutes. Capture initial frames/stage transitions and serial/journal diagnostics. Continue to require the wallpaper marker; do not relabel either result as a desktop boot.
2. After live desktop boot is genuinely confirmed, run separate usability checks for KDE applications, display/input, audio, and networking.
3. Test Anaconda only with a newly created disposable qcow2 disk. Inspect the target and storage summary; never expose a real or host disk. Verify permanent-user password/sudo, SELinux, firewall, reboot, and updates.
4. Record every VM result here as soon as it completes. Keep desktop boot, installation, security, hardware, and release gates open until direct evidence exists.
5. After Core testing, continue Core Light on `core-light/debian-xfce`. I fetched the branch at `483479a25310dde888b23c4fb76c1c04eb170481`; it contains README/docs only and no Debian build scripts, installer profile, CI workflow, or ISO. Its README sets a stricter ISO target of `<1,700,000,000` bytes. Preserve that target unless project requirements are reconciled, and keep Debian/Fedora build definitions separate.
6. The current Manus sandbox is ARM64 without `/dev/kvm` or QEMU. The new test uses an authorized x86_64 hosted runner.

## Earlier size trial

Run #42 (`49673155160`) produced a structurally inspected but oversized ISO: 2,037,264,384 bytes, SHA-256 `dac63a644881ca62ec879b5771ec02035ae987260753c696e22f4fc153b8dc5b`. Omitting Firefox's language pack did not close the size gap. Replacing Firefox with Falkon in Run #43 reduced the image enough to pass while preserving a browser.

## Update rule

Whenever a build, code change, test, or milestone finishes, update this file with the exact result and next action. State clearly whether evidence comes from a real build, static test, ISO inspection, or VM run. Do not mark boot, installation, security, hardware, or release gates as passed without direct evidence.

## Run #43 QEMU diagnosis and Core media-check fix — 2026-12-16

The failed QEMU run [49688096375](https://github.com/mhamedshasho/Redro-os-/actions/runs/49688096375) exercised both firmware modes against the unchanged Run #43 ISO (1,941,565,440 bytes; SHA-256 `d385b5a7ec94773fc2b8bf165b97725870f62c36d7150b2d2dfac10d3b3d54a2`). BIOS stopped in initrd with `checkisomd5@...REDRO_OS_CORE.service` failure and “Media check failed”; UEFI reached the GRUB menu, selected “Start Redro OS Core 45”, then remained visually black for 1,200 seconds. Neither mode displayed the Redro desktop.

Run #43 `program.log` provides a specific cause for the BIOS media-test failure: dracut included `checkisomd5@.service` but logged that `checkisomd5` was not found at `/usr/local/bin`, `/usr/bin`, `/usr/sbin`, `/sbin`, or `/bin`. The Fedora build host had `isomd5sum` installed, but the Kickstart target package list did not. Separately, Lorax successfully ran `implantisomd5` on `boot.iso` and logged “Setting supported flag to 0”; current evidence therefore does not support blaming a malformed embedded ISO checksum. The unavailable initramfs executable is the confirmed media-test failure, while UEFI's black screen remains unresolved.

Correction pushed to `work/core-iso-build` as `c4ceec3c62473dcac4ec1f547ad67091deda6d5d` (`fix(core): include live ISO media check utility`): add `isomd5sum` to the Fedora Core target, exact required-package inventory, and Kickstart regression test. The same commit adds time-stamped VGA/OCR checkpoints at 15, 60, 180, 300, and 540 seconds and makes QEMU ISO size/SHA verification configurable for future build artifacts. Local evidence: 9 QEMU Python tests, all 4 Core shell regression suites, Python compilation, `ksvalidator -v F45`, Bash syntax, and `git diff --check` passed.

Hosted rebuild **Run #46** completed successfully on commit `c4ceec3c62473dcac4ec1f547ad67091deda6d5d`: [Actions run 49697287352](https://github.com/mhamedshasho/Redro-os-/actions/runs/49697287352). ISO artifact [redro-os-core-iso-46, ID 16954790139](https://github.com/mhamedshasho/Redro-os-/actions/runs/49697287352/artifacts/16954790139); diagnostics artifact [ID 16954575543](https://github.com/mhamedshasho/Redro-os-/actions/runs/49697287352/artifacts/16954575543). Exact ISO size is `1,941,637,120` bytes (1.941637120 decimal GB), `58,362,880` bytes below the strict 2,000,000,000-byte limit. SHA-256: `13fab11a6f2fac001b5b1cd5f30684c343cab3d6f1f8a78f4dbf6bb6de1acb70`. Structural validation passed for size, filesystem, kernel/initramfs, BIOS/UEFI El Torito entries, and UEFI loader. Target inventory: 1,078 RPMs and 3,658,188,294 RPM-reported installed bytes; `isomd5sum` is present. Crucially, Run #46's dracut trace shows `/usr/bin/checkisomd5` copied into the initramfs and `dracut_install ... OK`; Lorax also successfully ran `implantisomd5`. This confirms the missing executable is corrected in the rebuilt image. This is a successful hosted ISO build/structural validation, **not** evidence of desktop boot or installation.

The QEMU workflow on `main` now accepts the build run/commit/artifact name/expected size/hash, records both GRUB configuration files, and stops each firmware test at 600 seconds while retaining early and staged screenshots and serial-log metadata. Workflow and this handoff were pushed to `main` as `dcb07db020909f15a9fa0e62a6dab0d029de682f`; local YAML parsing, all 8 embedded Bash syntax checks, and a fixture test of xorriso's two-file extraction command passed. QEMU run [49698891839](https://github.com/mhamedshasho/Redro-os-/actions/runs/49698891839) has been dispatched from `main` commit `538d0cfe922f7cbaebe5d6610f0ab84fa33a8ad8` against Run #46 and is queued. Inspect both GRUB configurations and checkpoint evidence when it finishes; do not claim desktop boot unless the Redro wallpaper tagline is visibly detected. BIOS and UEFI desktop gates, application usability, disposable-disk installation, installed-system security, hardware, and release gates all remain open.

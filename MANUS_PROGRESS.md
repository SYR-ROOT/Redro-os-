# Redro OS progress handoff

Last updated: 2026-12-16 02:56 +03:00

## Mission and branch layout

Redro OS Core is Fedora 45 with KDE Plasma. Its size milestone is an ISO strictly below 2,000,000,000 bytes with exact size, checksum, package inventory, and structural validation recorded. Core Light is a separate Debian XFCE edition and follows Core testing.

The active Core engineering branch is `work/core-iso-build`. Do not build from `main`; this file is the durable handoff. The latest Core commit is `78a3ef5bccc5d16583761c483e69e6b1678cde22` (`build(core): test Falkon browser footprint`).

## Core size milestone: Run #43 passed

Run #43 completed on commit `78a3ef5bccc5d16583761c483e69e6b1678cde22`. The Fedora package transaction, ISO composition, exact target RPM inventory, SquashFS report, and automated ISO validation all completed successfully.

- Actions run: [49676586738](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738)
- Verified ISO artifact: [redro-os-core-iso-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16943034187)
- Diagnostics artifact: [redro-os-core-diagnostics-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16942464934)
- ISO size: `1,941,565,440` bytes (1.941565440 decimal GB), which is `58,434,560` bytes below the strict maximum.
- SHA-256: `d385b5a7ec94773fc2b8bf165b97725870f62c36d7150b2d2dfac10d3b3d54a2`.
- The validator passed for the ISO filesystem, size, kernel/initramfs, BIOS/UEFI boot entries, and UEFI loader. The ISO contains `vmlinuz`, `initrd.img`, `EFI/BOOT/BOOTX64.EFI`, and `EFI/BOOT/grubx64.efi`.
- Target inventory: 1,077 RPMs and 3,658,125,247 RPM-reported installed bytes. Exact-name required-package checks passed. SquashFS is 1,653,279,080 bytes, XZ, with 1,048,576-byte blocks.
- The Falkon trial removed Firefox while retaining browser access. Falkon occupies 14,848,235 installed bytes; the Run #42 Firefox package occupied 314,968,273 bytes. Run #43's ISO is 95,698,944 bytes smaller than Run #42.

The build's structural checks are not a VM boot test. The build report explicitly marks BIOS/UEFI boot, installation, and VM validation as not performed. No ISO is release-ready yet.

## Next actions

1. Boot the Run #43 ISO in disposable UEFI and legacy BIOS VMs where supported. Verify the live KDE session and its display, keyboard, audio, network, Falkon, Dolphin, Konsole, settings, and Discover workflows.
2. Run Anaconda only against a newly created disposable virtual disk. Inspect the selected disk and storage summary before installation. Confirm live autologin, empty password, and passwordless sudo do not leak into the installed system. Test permanent-user password/sudo, SELinux, firewall, reboot, and updates.
3. The current Manus sandbox is ARM64, has no `/dev/kvm`, and has no QEMU installed. Use an authorized x86_64 runner/VM for the boot and installer tests. Keep all storage disposable; never touch a real disk.
4. Record VM/installer findings and update this file immediately when each test completes. The full local Run #43 evidence summary is `/home/ubuntu/redro-evidence/run43-results-summary.txt`; local paths may not persist, so rely on the GitHub run/artifacts above for durable build evidence.
5. After Core's VM and installer gates, continue Core Light on `core-light/debian-xfce`. The last inspected state, `483479a25310dde888b23c4fb76c1c04eb170481`, held documentation only and had no Debian XFCE build pipeline. Keep Debian and Fedora build definitions separate.

## Earlier size trial and history

Run #42 (`49673155160`) produced a structurally inspected but oversized ISO: 2,037,264,384 bytes, SHA-256 `dac63a644881ca62ec879b5771ec02035ae987260753c696e22f4fc153b8dc5b`. Omitting Firefox's language pack did not close the size gap. Replacing Firefox with Falkon in Run #43 reduced the image enough to pass while preserving a preinstalled browser.

Run #42 diagnostics: [artifact 16941579907](https://github.com/mhamedshasho/Redro-os-/actions/runs/49673155160/artifacts/16941579907). Run #43 logs and reports are saved locally under `/home/ubuntu/redro-evidence/run43-artifacts/` and `/home/ubuntu/redro-evidence/run43-job.log` in this sandbox.

## Update rule

Whenever a build, code change, test, or milestone finishes, update this file with the exact result and the next concrete action. State clearly whether evidence comes from a real build, static test, ISO inspection, or VM run. Do not mark boot, installation, security, hardware, or release gates as passed without direct evidence.

# Redro OS progress handoff

Last updated: 2026-12-16 02:48 +03:00

## Mission and branch layout

The immediate goal is a verified Redro OS Core ISO based on Fedora 45 and KDE Plasma with a file size strictly below 2,000,000,000 bytes. Core Light is a separate Debian XFCE edition and comes after Core reaches its ISO milestone.

The active Core engineering branch is `work/core-iso-build`. Do not build from `main`; this file is the durable progress handoff. The latest Core commit is `78a3ef5bccc5d16583761c483e69e6b1678cde22` (`build(core): test Falkon browser footprint`).

## Latest completed build: Run #42

Run #42 used commit `a6ebd2449fb4f02aabc3820099cfa6a75d1b3da0` and completed package installation, ISO composition, target RPM inventory capture, SquashFS inspection, and ISO structure checks. It failed only the strict size gate; no release ISO was published.

- Actions run: [49673155160](https://github.com/mhamedshasho/Redro-os-/actions/runs/49673155160)
- Diagnostics artifact: [redro-os-core-diagnostics-42](https://github.com/mhamedshasho/Redro-os-/actions/runs/49673155160/artifacts/16941579907)
- ISO size: `2,037,264,384` bytes. This is `37,264,384` bytes over the limit; the image must shrink by at least `37,264,385` bytes to pass.
- SHA-256: `dac63a644881ca62ec879b5771ec02035ae987260753c696e22f4fc153b8dc5b`.
- Target inventory: 1,079 RPMs and 3,958,346,974 RPM-reported installed bytes. The exact-name protected-package audit passed.
- SquashFS: 1,748,976,409 bytes, XZ compression, 1,048,576-byte blocks. The preserved ISO listing and boot report include kernel/initrd, EFI bootloader files, and BIOS/UEFI El Torito entries.
- The Firefox language-pack exclusion did not reduce the image enough. Run #42's ISO is 458,752 bytes smaller than Run #41, but Run #41 has no target inventory, so do not attribute that difference to one package.

Local evidence is under `/home/ubuntu/redro-evidence/run42-artifacts/`; the exact summary is `/home/ubuntu/redro-evidence/run42-results-summary.txt`. These local paths may not persist in a later environment. The GitHub run and artifact links above are the durable evidence.

## Current work: Run #43

Run #43 replaces preinstalled Firefox with Fedora's official Falkon browser. The target already contains `qt6-qtwebengine` for Discover, and Fedora's [Falkon package metadata](https://packages.fedoraproject.org/pkgs/falkon/falkon/fedora-45.html) lists that as a dependency. Firefox remains available from Fedora's official repositories and Discover. Arabic system locale, keyboard layout/switch, fonts, accessibility, graphics, firmware, security, installer, network/audio, and boot support remain in the profile.

- Source commit: `78a3ef5bccc5d16583761c483e69e6b1678cde22`.
- Actions run: [49676586738](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738).
- Status at this update: `in_progress`.
- Local Bash syntax, ShellCheck, Fedora 45 `ksvalidator`, all Core shell regression tests, workflow YAML parsing, and `git diff --check` passed before push.

Do not assume the Falkon dependency closure or ISO size until the hosted run completes. Once it finishes, record its conclusion, first causal error if it fails, exact ISO byte size and SHA-256 if composed, target inventory, superblock, structural reports, and artifact links in this file. Save the Actions log and diagnostics locally if available.

## Next actions

1. Inspect Run #43 `49676586738` and download its logs and diagnostics. If package resolution fails, fix the first causal error and rebuild.
2. If the ISO is still at or above 2,000,000,000 bytes, use the actual target RPM inventory to select another controlled reduction. Keep the required KDE desktop, browser, Discover/Qt dependency chain, Arabic system input/fonts, accessibility, firmware/drivers, kernel/boot, networking/audio, security, and installer support.
3. If an ISO passes the strict size gate, record the build commit, exact size, SHA-256, package manifest, SquashFS report, and ISO validation. Keep the verified ISO artifact and its links.
4. Complete VM boot and installer/security tests only in a disposable VM. The current Manus sandbox is ARM64, has no `/dev/kvm`, and has no QEMU installed, so it cannot directly provide a practical accelerated x86_64 VM test. Find an authorized x86_64 VM/runner that can use a disposable disk. Do not claim boot, installation, or security validation without evidence.
5. After Core has a size-compliant verified candidate, resume Core Light on `core-light/debian-xfce`. The last inspected state, `483479a25310dde888b23c4fb76c1c04eb170481`, contained documentation only and no Debian XFCE build pipeline. Keep Fedora and Debian build definitions separate.
6. Update this file whenever a build, test, code change, or milestone completes. At each update, replace the “Current work” status with the latest exact facts and leave the next concrete actions for the next agent.

## Open release gates

No ISO has passed the strict size ceiling. No VM boot, Anaconda install, permanent-user/sudo/autologin security, hardware, or update test has been completed. The active Core branch's README and `MANUS_HANDOFF.txt` also contain the build history; the canonical repository instructions and release gates are on `main` in `AGENTS.md`, `MANUS_EXECUTION_PLAN.txt`, `OWNER_AUTHORIZATION.txt`, and `RELEASE_GATES.txt`.

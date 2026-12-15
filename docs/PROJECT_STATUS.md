# Project Status

**Snapshot date:** 2026-12-15  
**Engineering baseline reviewed:** `work/core-iso-build` at `b65be7621aaf6b9f4c7615cdb50b91a950a3c727`

This document separates implemented work from plans and unverified behavior. Re-check GitHub branches, pull requests, and Actions before relying on run status.

## Current implementation

### Redro OS Core

| Area | Repository state |
|---|---|
| Base | Fedora Linux 45 |
| Desktop | KDE Plasma |
| Kickstart | `build/core/redro-core.ks` |
| Build script | `build/core/build-iso.sh` |
| CI workflow | `.github/workflows/build-core-iso.yml` |
| Display manager | SDDM |
| Installer packages | Anaconda graphical and text packages |
| Networking | NetworkManager and Wi-Fi |
| Security defaults | SELinux enforcing; Firewalld enabled |
| Branding | Logo and three image assets under `assets/images/` |
| Live user | `redro` with automatic sign-in and passwordless sudo for the experimental live session |
| Installed-system onboarding | Not yet proven; requires separate testing |

Source configuration does not prove that an ISO is bootable, installable, secure for permanent use, or compatible with all hardware.

### Core Light

Debian + XFCE is a planned edition, not a verified build in the reviewed baseline. The baseline contains no Core Light build script, installer profile, CI workflow, or package manifest. Treat it as planned until these deliverables exist and are tested.

## Build and pull-request snapshot

[GitHub Actions run #30](https://github.com/mhamedshasho/Redro-os-/actions/runs/49527365103):

- Source commit: `b65be7621aaf6b9f4c7615cdb50b91a950a3c727`.
- Final status: `completed`; conclusion: `failure`.
- The Fedora live-image build step failed. ISO publication was skipped; no ISO artifact was produced.
- The diagnostics artifact `redro-os-core-diagnostics-30` was produced (artifact ID `16875365661`).
- The downloaded log shows package installation and disk-image installation completed, then the pipeline entered initramfs rebuilding and `Building boot.iso`. The captured log ends shortly after `running x86.tmpl` and `Disk image erased`, with a final `SUMMARY` line but no explicit exception or exit code.
- The available log therefore does not establish the exact failure cause. Do not assume it is the earlier missing `EFI/BOOT` directory issue without new evidence.

Open draft pull requests at the time of this snapshot:

- [PR #1 — Build diagnostics and timeout](https://github.com/mhamedshasho/Redro-os-/pull/1)
- [PR #2 — ISO size limit and UEFI verification](https://github.com/mhamedshasho/Redro-os-/pull/2)

Neither was merged at snapshot time. Inspect their current state and diffs before using their changes.

## Release blockers

1. Produce an ISO from a known commit and preserve complete build logs.
2. Determine why run #30 failed during live ISO generation and add actionable failure diagnostics.
3. Verify ISO structure, boot files, exact byte size, and SHA-256.
4. Boot in a disposable VM using UEFI; test legacy BIOS if supported.
5. Verify KDE, display, networking, audio, and included applications.
6. Run Anaconda against a disposable virtual disk and inspect its storage decisions.
7. Verify permanent-user creation, password policy, sudo privileges, and that live-session autologin/passwordless sudo do not leak into the installed system.
8. Boot the installed system, reboot again, and apply normal Fedora updates.
9. Record VM configuration, results, limitations, and known issues.
10. Review included software and artwork licensing before distribution.

## Roadmap

### Priority 0 — Reliable Core build
- Produce actionable diagnostics and reliable failure codes.
- Verify required UEFI boot content.
- Keep successful ISO artifacts separate from diagnostic artifacts.
- Record package inventory, build metadata, byte size, and SHA-256.
- Resolve size-target discrepancies between documentation, build script, and open PRs.

### Priority 1 — Safe installation
- Test Anaconda storage behavior in a disposable VM.
- Separate live-session convenience from installed-system account policy.
- Define safe permanent-user onboarding.
- Document tested firmware and storage configurations.

### Priority 2 — User experience
- Review branding, wallpapers, localization, accessibility, and welcome flow.
- Test Discover and system updates.
- Document hardware limitations honestly.

### Priority 3 — Core Light
- Define a Debian stable release and XFCE package profile.
- Add an independent reproducible build process and CI workflow.
- Reuse shared Redro artwork without mixing package repositories.
- Test installation and first boot independently.

## Maintaining this file

Update the snapshot date, baseline commit, current build run, pull-request state, and blockers when engineering status changes. Keep facts separate from assumptions and plans.
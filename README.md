# Redro OS

Redro OS is a beginner-friendly Linux desktop project designed to make the transition from Windows straightforward. It customizes established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Official editions

| Edition | Base distribution | Desktop environment | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop |

Both editions are native Linux systems. Redro does not modify or redistribute Windows. Windows application compatibility is not guaranteed.

## Project direction

- Keep both editions independent and based on their upstream package ecosystems.
- Use mature upstream applications wherever possible.
- Keep routine desktop tasks accessible through graphical interfaces.
- Apply the Redro visual identity: charcoal/black surfaces, Redro-red accents, approved logo and wallpapers.
- Build an Arabic-friendly experience, with RTL support where appropriate and clear English fallback.
- Preserve upstream licenses, copyright notices, trademarks, and attribution.
- Never claim compatibility, performance, build success, or release readiness without test evidence.

## Current engineering focus

**Priority 1: produce a verified Redro OS Core ISO.** The Fedora 45 + KDE build has generated an ISO in CI, but the latest recorded image was 4,285,315,072 bytes (4.285 GB), above the strict 2,000,000,000-byte release ceiling. The latest build also exited with code 5 during post-build validation. It is not a release and has not passed VM boot or installation testing.

The active Core build work is on the `work/core-iso-build` branch. Relevant open work includes:
- [PR #5 — Core ISO output-path correction and Lorax diagnostics](https://github.com/mhamedshasho/Redro-os-/pull/5)
- [PR #2 — strict ISO size ceiling below 2 GB](https://github.com/mhamedshasho/Redro-os-/pull/2)
- [PR #3 — AI-agent and contributor documentation](https://github.com/mhamedshasho/Redro-os-/pull/3)
- [Issue #4 — Core ISO build investigation](https://github.com/mhamedshasho/Redro-os-/issues/4)

Read [AGENTS.md](AGENTS.md) and [MANUS_HANDOFF.txt](MANUS_HANDOFF.txt) before making changes. They identify the correct branches, known failures, current priorities, and owner authorization.

## ISO size requirement

The current release requirement is **strictly below 2,000,000,000 bytes** (decimal 2 GB). An ISO of exactly 2,000,000,000 bytes fails. Do not remove essential firmware, drivers, security updates, accessibility, network support, or boot support merely to meet the ceiling. Record exact byte size and SHA-256 for every candidate. If the limit cannot be met responsibly, report the measured result and trade-offs.

## Updates

- Core follows Fedora's official repositories and supported update mechanisms.
- Core Light follows Debian's official repositories and supported update mechanisms.
- Do not replace either distribution's package manager or mix their repositories.
- Clearly communicate when updates require a reboot.

## Safety and release policy

Do not install an experimental ISO on a computer containing important data. Test boot and installation in disposable virtual machines first. Verify the installer target disk, permanent-user creation, password and privilege policy, reboot, and updates. Live-session autologin or passwordless sudo must never silently become the installed system's security policy.

## Licensing and attribution

Review licensing and attribution for every included application and asset before distribution. Redro branding must not imply that upstream software was authored by Redro.

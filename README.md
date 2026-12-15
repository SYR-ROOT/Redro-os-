# Redro OS

Redro OS is a beginner-friendly Linux desktop distribution project designed to make the transition from Windows straightforward.

## Editions

| Edition | Base | Desktop | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop |

The editions use separate upstream package ecosystems. Redro customizes package selection, branding, defaults, live-session behavior, installer integration, and future Redro utilities. It does not maintain an independent kernel or package manager.

## Product principles

- Familiar desktop workflows with graphical tools for routine tasks.
- Mature upstream applications and official distribution repositories.
- Redro identity: charcoal/black surfaces, red accents, approved logo and wallpapers.
- Arabic-friendly UX and RTL readiness where practical.
- Preserve upstream licenses, notices, trademarks, and attribution.
- Keep security updates, firmware, drivers, accessibility, and supported boot paths.
- Never claim compatibility or release readiness without test evidence.

## Current engineering status

**Immediate priority: finish a verified Redro OS Core ISO.** Read [AGENTS.md](AGENTS.md), [MANUS_HANDOFF.txt](MANUS_HANDOFF.txt), and the canonical agent handoff files on the default branch before changing code.

The latest recorded CI Build #31 generated a top-level ISO, proving the output-path correction works, but the image measured 4,285,315,072 bytes (4.285 GB) and the job exited with code 5 during/after post-build validation. It was not published as a successful ISO artifact and has not passed VM boot or installation tests.

- [PR #5 — output-path fix and Lorax diagnostics](https://github.com/mhamedshasho/Redro-os-/pull/5)
- [PR #2 — strict size limit below 2 GB](https://github.com/mhamedshasho/Redro-os-/pull/2)
- [PR #3 — contributor and AI-agent documentation](https://github.com/mhamedshasho/Redro-os-/pull/3)
- [Issue #4 — Core ISO build investigation](https://github.com/mhamedshasho/Redro-os-/issues/4)
- [Build #31 logs and diagnostics](https://github.com/mhamedshasho/Redro-os-/actions/runs/49550321924)

## ISO size requirement

The current ceiling is **strictly below 2,000,000,000 bytes** (decimal 2 GB). An ISO at or above that value fails. Do not remove essential firmware, drivers, security, accessibility, network, installer, or boot support merely to meet the limit. See [docs/ISO_SIZE_BUDGET.md](docs/ISO_SIZE_BUDGET.md).

## Updates

Core follows Fedora's supported repositories and update mechanisms. Core Light follows Debian's supported repositories and update mechanisms. Never mix the distributions' package repositories.

## Safety

Test experimental ISOs in disposable virtual machines. Do not install on a computer containing important data. Verify the installer target, permanent-user creation, password/sudo policy, reboot, and updates. Live-session autologin and passwordless sudo must not leak into the installed system.

## Licensing

Review licenses and attribution for every application and asset before distribution.

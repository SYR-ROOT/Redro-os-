#!/usr/bin/env bash
set -Eeuo pipefail

REQUIRED_PACKAGES=(
  plasma-desktop
  plasma-workspace
  sddm
  dolphin
  konsole
  kate
  ark
  spectacle
  firefox
  firefox-langpacks
  plasma-discover
  plasma-discover-notifier
  qt6-qtwebview
  PackageKit
  PackageKit-Qt6
  dnf5daemon-server
  appstream-data
  anaconda
  anaconda-core
  kernel-core
  kernel-modules-core
  grub2-pc-modules
  grub2-efi-x64
  grub2-efi-x64-cdboot
  shim-x64
  NetworkManager-wifi
  NetworkManager-bluetooth
  wpa_supplicant
  bluez
  pipewire-pulseaudio
  pipewire-alsa
  wireplumber
  alsa-utils
  orca
  speech-dispatcher
  espeak-ng
  firewalld
  policycoreutils
  selinux-policy-targeted
  sudo
  btrfs-progs
  dosfstools
  exfatprogs
  ntfs-3g
  parted
  lvm2
  cryptsetup
  glibc-langpack-en
  glibc-langpack-ar
  google-noto-sans-vf-fonts
  google-noto-sans-arabic-vf-fonts
  google-noto-naskh-arabic-vf-fonts
  google-noto-emoji-fonts
  linux-firmware
  nvidia-gpu-firmware
  amd-gpu-firmware
  atheros-firmware
  iwlwifi-mvm-firmware
  mt7xxx-firmware
  mesa-dri-drivers
  mesa-vulkan-drivers
)

if [[ "${1:-}" == '--list-required' ]]; then
  printf '%s\n' "${REQUIRED_PACKAGES[@]}"
  exit 0
fi

MANIFEST="${1:?Usage: validate-target-package-requirements.sh TARGET_PACKAGE_MANIFEST}"
[[ -r "$MANIFEST" ]] || { printf 'ERROR: target package manifest is missing or unreadable: %s\n' "$MANIFEST" >&2; exit 2; }
[[ -s "$MANIFEST" ]] || { printf 'ERROR: target package manifest is empty: %s\n' "$MANIFEST" >&2; exit 2; }

missing=()
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! grep -Eq "^${package}-" "$MANIFEST"; then
    missing+=("$package")
  fi
done

if (( ${#missing[@]} > 0 )); then
  printf 'ERROR: target ISO is missing required package(s): %s\n' "${missing[*]}" >&2
  exit 1
fi

printf '%s\n' 'Target package requirements: PASS'

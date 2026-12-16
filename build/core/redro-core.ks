lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us,ara' --switch='grp:alt_shift_toggle'
timezone Etc/UTC --utc
network --bootproto=dhcp --device=link --activate
url --url=https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/
repo --name=fedora-updates --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f45&arch=x86_64
rootpw --lock
firewall --enabled
selinux --enforcing
services --enabled=NetworkManager
zerombr
clearpart --all --initlabel
part /boot/efi --size=600 --fstype=efi
part /boot --size=1024 --fstype=ext4
part / --size=16384 --fstype=ext4 --grow
bootloader --timeout=5

%packages --excludedocs --inst-langs=en_US:en:ar --exclude-weakdeps
# Fedora system/security baseline, graphical drivers, accessibility and hardware firmware.
@core
@base-graphical
@desktop-accessibility
@hardware-support
linux-firmware
orca
speech-dispatcher
espeak-ng

# Plasma shell, settings, session services, and standard Redro desktop applications.
plasma-desktop
plasma-workspace
plasma-workspace-x11
kwin
plasma-systemsettings
plasma-nm
plasma-pa
powerdevil
kscreen
kinfocenter
kde-gtk-config
plasma-breeze
breeze-icon-theme
xdg-desktop-portal-kde
sddm

# File management, terminal, text editing, archives, screenshots, and web access.
dolphin
konsole
kate
ark
spectacle
falkon

# Graphical application and update path through Fedora package management.
plasma-discover
plasma-discover-notifier
# QtWebEngine requires the matching Qt PDF package in Fedora 45.
qt6-qtpdf
PackageKit
PackageKit-Qt6
dnf5daemon-server
appstream-data

# Network, audio, removable storage, installer and boot support.
NetworkManager-wifi
NetworkManager-bluetooth
wpa_supplicant
bluez
pipewire-pulseaudio
pipewire-alsa
wireplumber
alsa-utils
udisks2
anaconda
anaconda-tui
dracut-live
# The GRUB test-media entry starts checkisomd5 from the live initramfs.
isomd5sum
kernel
grub2-pc-modules
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64

# Keep filesystem recovery/removable-media tools and explicit security essentials.
btrfs-progs
dosfstools
exfatprogs
ntfs-3g
parted
lvm2
cryptsetup
firewalld
policycoreutils
selinux-policy-targeted
sudo
nano
vim-minimal

# English and Arabic locale coverage with variable fonts and dedicated Arabic families.
glibc-langpack-en
glibc-langpack-ar
default-fonts-core-sans
default-fonts-core-mono
google-noto-sans-fonts
google-noto-sans-vf-fonts
google-noto-sans-arabic-vf-fonts
google-noto-naskh-arabic-vf-fonts
google-noto-emoji-fonts

# Keep Noto Sans for KDE settings and Qt PDF for Discover's QtWebEngine dependency.
# These large weak/default desktop payloads are deliberately not included.
# Falkon reuses QtWebEngine already installed for Discover; Firefox can be installed from Fedora later.
-glibc-all-langpacks
-plasma-workspace-wallpapers
-firefox
-firefox-langpacks
%end

%post
set -eux
systemctl enable NetworkManager
install -d -m 0755 /etc/systemd/system/graphical.target.wants
ln -sfn /usr/lib/systemd/system/sddm.service /etc/systemd/system/graphical.target.wants/sddm.service
useradd --create-home --groups wheel redro
passwd -d redro
install -d -m 0755 /etc/sddm.conf.d
cat > /etc/sddm.conf.d/redro-autologin.conf <<'EOF'
[Autologin]
User=redro
Session=plasma
Relogin=false
EOF
cat > /etc/sudoers.d/90-redro-live <<'EOF'
redro ALL=(ALL) NOPASSWD: ALL
EOF
chmod 0440 /etc/sudoers.d/90-redro-live
visudo -cf /etc/sudoers.d/90-redro-live
test "$(id -u redro)" -ge 1000
test -s /etc/sddm.conf.d/redro-autologin.conf
install -d -m 0755 /etc/skel/Pictures/Redro
install -d -m 0755 /usr/share/backgrounds/redro
install -d -m 0755 /usr/share/redro/showcase
cat > /etc/redro-release <<'EOF'
Redro OS Core
Based on Fedora Linux 45
Desktop: KDE Plasma
Build channel: Experimental
Product URL: https://github.com/mhamedshasho/Redro-os-
EOF
cat > /etc/issue <<'EOF'
Redro OS Core - Experimental
Based on Fedora Linux 45 with KDE Plasma

EOF
cat > /etc/motd <<'EOF'
Welcome to Redro OS Core.
This is an experimental Fedora-based live system.
Back up important files before installing or changing partitions.
EOF
%end

%post --nochroot
set -eux
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/pixmaps/redro-logo.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 1.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-1.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 2.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-2.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 3.png" "$INSTALL_ROOT/usr/share/redro/showcase/desktop-concept.png"
install -d -m 0755 "$INSTALL_ROOT/home/redro/.config"
cat > "$INSTALL_ROOT/home/redro/.config/plasma-org.kde.plasma.desktop-appletsrc" <<'EOF'
[Containments][1]
activityId=
formfactor=0
immutability=1
lastScreen=0
location=0
plugin=org.kde.plasma.folder
wallpaperplugin=org.kde.image

[Containments][1][Wallpaper][org.kde.image][General]
Image=file:///usr/share/backgrounds/redro/wallpaper-1.png
EOF
chown -R 1000:1000 "$INSTALL_ROOT/home/redro"
%end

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
@core
@base-graphical
@desktop-accessibility
@hardware-support
linux-firmware
orca
speech-dispatcher
espeak-ng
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
breeze-gtk
xdg-desktop-portal-kde
sddm
dolphin
konsole
kate
ark
spectacle
falkon
plasma-discover
plasma-discover-notifier
qt6-qtpdf
PackageKit
PackageKit-Qt6
dnf5daemon-server
appstream-data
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
isomd5sum
kernel
grub2-pc-modules
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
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
glibc-langpack-en
glibc-langpack-ar
default-fonts-core-sans
default-fonts-core-mono
google-noto-sans-fonts
google-noto-sans-vf-fonts
google-noto-sans-arabic-vf-fonts
google-noto-naskh-arabic-vf-fonts
google-noto-emoji-fonts
-glibc-all-langpacks
-plasma-workspace-wallpapers
-firefox
-firefox-langpacks
%end

%post
set -eux
systemctl enable NetworkManager
systemctl set-default graphical.target
systemctl enable sddm.service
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
install -d -m 0755 /usr/share/color-schemes
cat > /usr/share/color-schemes/Redro.colors <<'EOF'
[General]
Name=Redro
ColorScheme=Redro
shadeSortColumn=true

[Colors:Window]
BackgroundNormal=24,24,27
BackgroundAlternate=32,32,36
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:View]
BackgroundNormal=19,19,22
BackgroundAlternate=29,29,33
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Button]
BackgroundNormal=39,39,44
BackgroundAlternate=48,48,54
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Selection]
BackgroundNormal=190,20,45
BackgroundAlternate=150,15,35
ForegroundNormal=255,255,255
ForegroundInactive=235,220,223
ForegroundActive=255,255,255
ForegroundLink=255,255,255
ForegroundVisited=245,220,225
DecorationFocus=235,55,75
DecorationHover=255,90,105

[Colors:Tooltip]
BackgroundNormal=35,25,28
BackgroundAlternate=45,30,34
ForegroundNormal=255,245,247
ForegroundInactive=190,170,175
ForegroundActive=255,255,255
ForegroundLink=255,100,120
ForegroundVisited=220,120,140
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Complementary]
BackgroundNormal=20,20,23
BackgroundAlternate=30,30,34
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75
EOF
cat > /etc/skel/.config-kde-redro-defaults <<'EOF'
[General]
ColorScheme=Redro
AccentColor=190,20,45

[Icons]
Theme=breeze-dark

[KDE]
widgetStyle=Breeze
EOF
install -d -m 0755 /etc/skel/.config
install -m 0644 /etc/skel/.config-kde-redro-defaults /etc/skel/.config/kdeglobals
rm -f /etc/skel/.config-kde-redro-defaults
install -d -m 0755 /home/redro/.config
install -m 0644 /etc/skel/.config/kdeglobals /home/redro/.config/kdeglobals
install -d -m 0755 /usr/local/share/redro
cat > /usr/local/share/redro/terminal-logo.sh <<'EOF'
printf '\\033[31m'
printf '  ██████╗ ███████╗██████╗ ██████╗  ██████╗\n'
printf '  ██╔══██╗██╔════╝██╔══██╗██╔══██╗██╔═══██╗\n'
printf '  ██████╔╝█████╗  ██║  ██║██████╔╝██║   ██║\n'
printf '  ██╔══██╗██╔══╝  ██║  ██║██╔══██╗██║   ██║\n'
printf '  ██║  ██║███████╗██████╔╝██║  ██║╚██████╔╝\n'
printf '  ╚═╝  ╚═╝╚══════╝╚═════╝ ╚═╝  ╚═╝ ╚═════╝\n'
printf '\\033[0m'
printf '  \\033[1;37mRedro OS\\033[0m  \\033[90m|\\033[0m  \\033[31mCore\\033[0m  \\033[90m|\\033[0m  Fedora Linux 45\n'
printf '  \\033[90mA minimal desktop, built for your everyday work.\\033[0m\n\n'
EOF
chmod 0644 /usr/local/share/redro/terminal-logo.sh
for user_rc in /etc/skel/.bashrc /home/redro/.bashrc; do
  touch "$user_rc"
  if ! grep -q 'terminal-logo.sh' "$user_rc"; then
    cat >> "$user_rc" <<'EOF'

if [[ $- == *i* ]] && [[ -r /usr/local/share/redro/terminal-logo.sh ]]; then
  source /usr/local/share/redro/terminal-logo.sh
fi
EOF
  fi
done
cat > /etc/redro-release <<'EOF'
Redro OS Core
Based on Fedora Linux 45
Desktop: KDE Plasma
Appearance: Redro Dark with red accents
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
install -d -m 0755 "$INSTALL_ROOT/home/redro/.config" "$INSTALL_ROOT/etc/skel/.config"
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
install -m 0644 "$INSTALL_ROOT/home/redro/.config/plasma-org.kde.plasma.desktop-appletsrc" "$INSTALL_ROOT/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc"
install -m 0644 "$INSTALL_ROOT/home/redro/.config/kdeglobals" "$INSTALL_ROOT/etc/skel/.config/kdeglobals"
chown -R 1000:1000 "$INSTALL_ROOT/home/redro"
%end

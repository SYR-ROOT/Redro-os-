lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone Etc/UTC --utc
rootpw --lock
firewall --enabled
selinux --enforcing
services --enabled=NetworkManager,sddm
bootloader --timeout=5

%packages
@kde-desktop-environment
anaconda
anaconda-tui
firefox
dolphin
konsole
kate
ark
spectacle
plasma-discover
NetworkManager-wifi
firewalld
kernel
sudo
nano
git
vim-minimal
-@kde-apps
%end

%post
set -eux
systemctl enable NetworkManager
systemctl enable sddm
useradd --create-home --groups wheel redro
passwd --delete redro
install -d -m 0755 /etc/sddm.conf.d
cat > /etc/sddm.conf.d/redro-autologin.conf <<'EOF'
[Autologin]
User=redro
Session=plasmax11
Relogin=false
EOF
cat > /etc/sudoers.d/90-redro-live <<'EOF'
redro ALL=(ALL) NOPASSWD: ALL
EOF
chmod 0440 /etc/sudoers.d/90-redro-live
install -d -m 0755 /etc/skel/Pictures/Redro
install -d -m 0755 /usr/share/backgrounds/redro
cat > /etc/os-release.dummy <<'EOF'
REDRO_EDITION="Redro OS Core"
EOF
%end

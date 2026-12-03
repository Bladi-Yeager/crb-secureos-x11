#!/bin/bash
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
dest=$(realpath "$1")
test "$(id -u)" = 0
test -d "$dest"
cd "$src"
tar -czf "$dest/fuentes-CRB-SecureOS-1.2.tar.gz" construir-aula.sh integrar-aula.sh integrar-terminal.sh perfil aula terminal idioma integrar-marca.sh identidad integrar-barra.sh barra integrar-centro.sh centro
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build
mkdir -p trabajo
cd trabajo
args=(
  --distribution trixie --architecture amd64 --binary-image iso-hybrid
  --image-name CRB-SecureOS --iso-volume CRB_SECUREOS
  --iso-application "CRB SecureOS Live" --iso-publisher "CRB SecureOS"
  --debian-installer none --bootloaders "syslinux grub-efi"
  --apt-recommends false --apt-indices false
  --firmware-chroot false --firmware-binary false
  --chroot-squashfs-compression-type zstd
  --bootappend-live "boot=live components persistence persistence-label=crb-home quiet hostname=crb-secureos username=crb locales=es_ES.UTF-8 keyboard-layouts=us timezone=America/La_Paz"
)
lb config "${args[@]}"
inc=config/includes.chroot
mkdir -p "$inc/etc/skel/.config/i3" "$inc/etc/lightdm/lightdm.conf.d"
mkdir -p "$inc/usr/share/crb-secureos" config/package-lists
cp "$src/perfil/"* "$inc/etc/skel/.config/i3/"
cat > "$inc/etc/lightdm/lightdm.conf.d/80-crb.conf" <<'FIN'
[Seat:*]
user-session=i3
autologin-session=i3
FIN
cat > "$inc/usr/share/crb-secureos/os-release" <<'FIN'
PRETTY_NAME="CRB SecureOS 1.2 (Debian 13)"
NAME="CRB SecureOS"
VERSION_ID="1.2"
VERSION="1.2"
ID=crbsecureos
ID_LIKE=debian
VERSION_CODENAME=trixie
DEBIAN_CODENAME=trixie
FIN
ln -sfn /usr/share/crb-secureos/os-release "$inc/etc/os-release"
echo 'CRB SecureOS 1.2 - Debian 13' > "$inc/etc/issue"
cat > config/package-lists/crb.list.chroot <<'FIN'
live-boot
live-config
live-config-systemd
systemd-sysv
locales
user-setup
sudo
dbus-x11
dbus-user-session
xserver-xorg
xserver-xorg-video-all
xserver-xorg-input-libinput
x11-xserver-utils
xwallpaper
x11-utils
xauth
lightdm
lightdm-gtk-greeter
i3-wm
i3status
i3blocks
suckless-tools
xterm
fish
lsd
fonts-symbola
fonts-dejavu
nano
less
network-manager
network-manager-l10n
ca-certificates
git
gnupg
firefox-esr
firefox-esr-l10n-es-es
calamares
calamares-settings-debian
grub-pc-bin
grub-efi-amd64-bin
grub2-common
efibootmgr
dosfstools
squashfs-tools
FIN
bash "$src/integrar-aula.sh" "$src/aula" "$inc"
bash "$src/integrar-terminal.sh" "$src/terminal" "$inc"
sh "$src/integrar-marca.sh" "$src/identidad" "$inc"
sh "$src/integrar-barra.sh" "$src/barra" "$inc"
sh "$src/centro/empaquetar.sh" "$PWD/config/packages.chroot"
sh "$src/integrar-centro.sh" "$src/centro" "$inc"
for splash in isolinux/splash.png boot/grub/splash.png; do
    install -Dm0644 "$src/identidad/arranque.png" "config/includes.binary/$splash"
done
install -d config/hooks/live
install -m 0755 "$src"/idioma/*.hook.* config/hooks/live/
lb build
iso=CRB-SecureOS-amd64.hybrid.iso
test -s "$iso"
name=CRB-SecureOS-1.2-amd64.iso
cp "$iso" "$dest/$name.part"
mv "$dest/$name.part" "$dest/$name"
cd "$dest"
sha256sum "$name" > "$name.sha256"
echo ISO-EXPORTADA

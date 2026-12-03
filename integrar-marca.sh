#!/bin/sh
set -eu
art=$1
root=$2
install -Dm0644 "$art/escritorio.png" "$root/usr/share/backgrounds/crb-secureos/escritorio.png"
install -Dm0644 "$art/escudo.png" "$root/usr/share/icons/hicolor/512x512/apps/crb-secureos.png"
install -Dm0755 "$art/crb-fondo" "$root/usr/local/bin/crb-fondo"
install -Dm0644 "$art/85crb-identidad" "$root/etc/X11/Xsession.d/85crb-identidad"
profile="$root/etc/skel/.config/i3/config"
sed -i '/^exec_always --no-startup-id xsetroot .*fondo\.xbm"$/c\exec_always --no-startup-id /usr/local/bin/crb-fondo' "$profile"
os="$root/usr/share/crb-secureos/os-release"
if ! grep -q '^LOGO=' "$os"; then printf '%s\n' 'LOGO=crb-secureos' >> "$os"; fi

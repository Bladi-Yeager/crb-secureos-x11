#!/bin/sh
set -eu
src=$1
root=$2
install -Dm0755 "$src/crb-ajustes" "$root/usr/local/bin/crb-ajustes"
install -Dm0644 "$src/barra.conf" "$root/etc/crb-secureos/barra.conf"
install -Dm0755 "$src/actualizar-perfil" "$root/usr/local/lib/crb-secureos/actualizar-barra"
install -Dm0644 "$src/86crb-barra" "$root/etc/X11/Xsession.d/86crb-barra"
python3 "$src/actualizar-perfil" "$root/etc/skel/.config/i3/config"

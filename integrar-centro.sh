#!/bin/sh
set -eu
src=$1
root=$2
install -Dm0644 "$src/catalogo.tsv" "$root/usr/share/crb-centro/catalogo.tsv"
install -Dm0755 "$src/crb-centro" "$root/usr/local/lib/crb-secureos/crb-centro"
install -Dm0755 "$src/instalar" "$root/usr/local/lib/crb-secureos/instalar-apps"
install -Dm0755 "$src/crb-aplicaciones" "$root/usr/local/bin/crb-aplicaciones"
install -Dm0755 "$src/actualizar-centro" "$root/usr/local/lib/crb-secureos/actualizar-centro"
install -Dm0644 "$src/87crb-centro" "$root/etc/X11/Xsession.d/87crb-centro"
install -Dm0644 "$src/crb-aplicaciones.desktop" "$root/usr/share/applications/crb-aplicaciones.desktop"
python3 "$src/actualizar-centro" "$root/etc/skel/.config/i3/config"

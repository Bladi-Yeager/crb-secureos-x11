#!/bin/sh
# El paquete instala el centro en /usr. Estos enlaces conservan los atajos CRB.
set -eu
src=$1
root=$2
install -d "$root/usr/local/bin" "$root/usr/local/lib/crb-secureos"
ln -sfn /usr/lib/crb-centro/crb-centro "$root/usr/local/lib/crb-secureos/crb-centro"
ln -sfn /usr/lib/crb-centro/instalar-apps "$root/usr/local/lib/crb-secureos/instalar-apps"
ln -sfn /usr/bin/crb-aplicaciones "$root/usr/local/bin/crb-aplicaciones"
install -Dm0755 "$src/actualizar-centro" "$root/usr/local/lib/crb-secureos/actualizar-centro"
install -Dm0644 "$src/87crb-centro" "$root/etc/X11/Xsession.d/87crb-centro"
python3 "$src/actualizar-centro" "$root/etc/skel/.config/i3/config"

#!/bin/sh
# Construye el paquete en Debian o Ubuntu, sin privilegios de administrador.
set -eu
src=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
salida=${1:-.}
mkdir -p "$salida"
salida=$(realpath "$salida")
raiz=$(mktemp -d)
chmod 0755 "$raiz"
temporal=$(mktemp -p "$salida" .crb-centro.XXXXXXXX)
trap 'rm -rf -- "$raiz"; rm -f -- "$temporal"' EXIT
install -Dm0644 "$src/control.deb" "$raiz/DEBIAN/control"
install -Dm0755 "$src/crb-centro" "$raiz/usr/lib/crb-centro/crb-centro"
install -Dm0755 "$src/instalar" "$raiz/usr/lib/crb-centro/instalar-apps"
install -Dm0644 "$src/lanzar.py" "$raiz/usr/lib/crb-centro/lanzar.py"
install -Dm0644 "$src/catalogo.tsv" "$raiz/usr/share/crb-centro/catalogo.tsv"
install -Dm0755 "$src/crb-aplicaciones" "$raiz/usr/bin/crb-aplicaciones"
install -Dm0644 "$src/crb-aplicaciones.desktop" "$raiz/usr/share/applications/crb-aplicaciones.desktop"
install -Dm0644 "$src/selector.py" "$raiz/usr/lib/crb-centro/selector.py"
install -d "$raiz/usr/share/crb-centro/iconos"
install -m0644 "$src"/iconos/*.png "$raiz/usr/share/crb-centro/iconos/"
install -Dm0644 "$src/iconos/pictogramas.tsv" "$raiz/usr/share/crb-centro/pictogramas.tsv"
install -Dm0644 "$src/iconos/CRBPictogramas.ttf" "$raiz/usr/share/fonts/truetype/crb/CRBPictogramas.ttf"
install -Dm0644 "$src/iconos/licencia-fa.txt" "$raiz/usr/share/doc/crb-centro/licencia-iconos.txt"
install -Dm0644 "$src/iconos/licencia-liberation.txt" "$raiz/usr/share/doc/crb-centro/licencia-tipografia.txt"
version=$(sed -n 's/^Version: //p' "$src/control.deb")
dpkg-deb --root-owner-group --build "$raiz" "$temporal" >/dev/null
nombre="$salida/crb-centro_${version}_all.deb"
mv -f -- "$temporal" "$nombre"
printf '%s\n' "$nombre"

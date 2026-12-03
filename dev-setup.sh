#!/bin/bash
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd)
grupo=
wm=
uso() { echo 'Uso: sudo ./dev-setup.sh [--group web|editors|services|full] [--wm i3|hyprland]'; }
while (( $# )); do
    case "$1" in
        --group) grupo=${2:?Falta el grupo}; shift 2;;
        --wm) wm=${2:?Falta el gestor}; shift 2;;
        -h|--help) uso; exit 0;;
        *) uso >&2; exit 2;;
    esac
done
case "$grupo" in ''|web|editors|services|full) ;; *) uso >&2; exit 2;; esac
case "$wm" in ''|i3|hyprland) ;; *) uso >&2; exit 2;; esac
if [ -z "$grupo$wm" ]; then uso; exit 2; fi
test "$(id -u)" = 0 || { echo 'Ejecuta con sudo.' >&2; exit 1; }
. /etc/os-release
case " $ID ${ID_LIKE:-} " in *' debian '*) ;; *) echo 'Este perfil requiere una base Debian 13 con APT.' >&2; exit 1;; esac
test "${DEBIAN_CODENAME:-${VERSION_CODENAME:-}}" = trixie || { echo 'Se requiere Debian trixie.' >&2; exit 1; }
export DEBIAN_FRONTEND=noninteractive
if [[ "$wm" = hyprland ]]; then
    key=/usr/share/keyrings/debian-archive-keyring.pgp
    [ -f "$key" ] || key=/usr/share/keyrings/debian-archive-keyring.gpg
    echo "deb [signed-by=$key] https://deb.debian.org/debian trixie-backports main" >/etc/apt/sources.list.d/crb-backports.list
fi
if [[ ${CRB_APT_ACTUALIZADO:-0} != 1 ]]; then apt-get update; fi
paquetes() {
    local pkgs
    read -ra pkgs <<< "$(tr '\n' ' ' < "$base/desarrollo/paquetes-$1")"
    apt-get -y --no-install-recommends install "${pkgs[@]}"
}
if [[ "$grupo" = web || "$grupo" = full ]]; then
    printf '%s\n' 'phpmyadmin phpmyadmin/dbconfig-install boolean false' 'phpmyadmin phpmyadmin/reconfigure-webserver multiselect apache2' | debconf-set-selections
    paquetes web
    bash "$base/desarrollo/web/instalar-perfil"
fi
if [[ "$grupo" = services || "$grupo" = full ]]; then
    paquetes servicios
    bash "$base/desarrollo/servicios"
fi
if [[ "$grupo" = editors || "$grupo" = full ]]; then
    paquetes editores
    bash "$base/desarrollo/editores"
fi
if [[ -n "$wm" ]]; then bash "$base/desarrollo/gestor" "$wm"; fi

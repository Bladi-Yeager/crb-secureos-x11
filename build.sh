#!/bin/bash
# Genera la edición B-X11 de CRB SecureOS con Debian 13.
set -euo pipefail
test "$(id -u)" = 0 || { echo 'Ejecuta con sudo.' >&2; exit 1; }
src=$(cd "$(dirname "$0")" && pwd)
dest=$(realpath -m "${1:?Indica la carpeta de salida}")
mkdir -p "$dest"
iso="$dest/CRB-SecureOS-1.3-B-X11-amd64.iso"
test ! -e "$iso" || { echo "Ya existe $iso. Elige otra carpeta."; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get -y install live-build squashfs-tools xorriso ca-certificates
trabajo=$(mktemp -d /var/tmp/crb-build.XXXXXXXX)
echo "Directorio de construcción: $trabajo"
if [[ $# -ge 2 ]]; then
    seed=$(realpath "$2")
else
    mkdir -p "$trabajo/base" "$trabajo/receta"
    (cd "$src"; tar --exclude=.git --exclude=trabajo -cf - .) | tar -xf - -C "$trabajo/receta"
    bash "$trabajo/receta/construir-aula.sh" "$trabajo/base"
    seed="$trabajo/base/CRB-SecureOS-1.2-amd64.iso"
fi
test -s "$seed"
xorriso -osirrox on -indev "$seed" -extract /live/filesystem.squashfs "$trabajo/base.squashfs"
unsquashfs -no-progress -d "$trabajo/root" "$trabajo/base.squashfs" >/dev/null
root="$trabajo/root"
mkdir -p "$root/opt/crb" "$root/etc/postgresql-common/createcluster.d"
cp -a "$src/desarrollo" "$src/dev-setup.sh" "$root/opt/crb/"
printf '#!/bin/sh\nexit 101\n' > "$root/usr/sbin/policy-rc.d"
chmod 0755 "$root/usr/sbin/policy-rc.d"
printf '%s\n' 'create_main_cluster = false' > "$root/etc/postgresql-common/createcluster.d/90-crb.conf"
cat /etc/resolv.conf > "$root/etc/resolv.conf"
cat > "$root/etc/apt/sources.list" <<'EOF'
deb https://deb.debian.org/debian trixie main
deb https://deb.debian.org/debian trixie-updates main
deb https://security.debian.org/debian-security trixie-security main
EOF
"$src/desarrollo/con-raiz" "$root" bash /opt/crb/dev-setup.sh --group full --wm i3
bash "$src/desarrollo/sellar" "$root" i3
unshare --mount --propagation private bash "$src/desarrollo/empaquetar" "$root" "$seed" "$dest/CRB-SecureOS-1.3-B-X11-amd64.iso"
printf 'Imagen y suma guardadas en %s\n' "$dest"

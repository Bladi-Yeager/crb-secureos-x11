#!/bin/sh
set -eu
material=$1
destino=$2
curso="$destino/etc/skel/Practicas-CRB"
perfil="$destino/etc/skel/.config/i3"
test -f "$perfil/config"
test -f "$perfil/status.conf"
install -d -m 0755 "$curso" "$destino/usr/local/bin"
for ficha in GUIA.txt aula.py envio-a.txt envio-b.txt huella-aprobada.txt eventos.log; do
    install -m 0644 "$material/$ficha" "$curso/$ficha"
done
cat > "$destino/usr/local/bin/crb-aula" <<'FIN'
#!/bin/sh
cd "$HOME/Practicas-CRB" || exit 1
exec less GUIA.txt
FIN
chmod 0755 "$destino/usr/local/bin/crb-aula"
atajo='bindsym $mod+F1 exec $terminal -e crb-aula'
if ! grep -Fqx "$atajo" "$perfil/config"; then
    printf '\n%s\n' "$atajo" >> "$perfil/config"
fi
sed -i 's/CRB SecureOS   |/CRB SecureOS  Win+F1: Aula   |/' "$perfil/status.conf"

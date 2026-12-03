#!/bin/sh
set -eu
src=$1
root=$2
skel="$root/etc/skel"
install -d "$skel/.config/fish" "$root/usr/local/bin"
install -m 0644 "$src/config.fish" "$skel/.config/fish/config.fish"
install -m 0755 "$src/terminal-crb" "$root/usr/local/bin/terminal-crb"
sed -i 's@^set \$terminal .*@set $terminal /usr/local/bin/terminal-crb@;s@"1:Terminal"@"1:KeyFox"@' "$skel/.config/i3/config"
sed -i 's@^set \$ws1 "1:Terminal CRB"$@set $ws1 "1:KeyFox"@' "$skel/.config/i3/config"
install -Dm0644 "$src/88crb-keyfox" "$root/etc/X11/Xsession.d/88crb-keyfox"

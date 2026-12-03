# Bienvenida de KeyFox. Los comandos y scripts no interactivos siguen su curso normal.
function fish_greeting
    if not isatty stdout; or test "$TERM" = dumb; or not set -q XTERM_VERSION
        return
    end
    set_color 83d9bc
    printf '▰'
    for bloque in 1 2
        sleep 0.025
        printf '▰'
    end
    printf '  KEYFOX'
    set_color normal
    printf '   /   sesión local\n'
    set_color acb8ce
    printf 'Windows  Buscar     Windows + A  Aplicaciones\n'
    set_color normal
    set -l config_dir ~/.config
    if set -q XDG_CONFIG_HOME; set config_dir $XDG_CONFIG_HOME; end
    if test -f "$config_dir/crb-inicio/sonido"
        if test -x ~/.local/bin/crb-inicio
            ~/.local/bin/crb-inicio tono >/dev/null 2>/dev/null &
        else
            /usr/local/bin/crb-inicio tono >/dev/null 2>/dev/null &
        end
        disown
    end
end

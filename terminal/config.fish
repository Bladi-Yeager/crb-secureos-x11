if status is-interactive
    set -g fish_color_autosuggestion 81959f
    set -g fish_color_command 83d9bc
    set -g fish_color_param edf5f4
    set -g fish_greeting
    bind tab accept-autosuggestion or complete

    function fish_prompt
        set_color 83d9bc
        printf 'KeyFox'
        set_color normal
        printf ' %s ❯ ' (prompt_pwd)
    end

    function fish_title
        printf 'KeyFox'
    end

    function ls --wraps lsd --description 'Listar carpetas y archivos'
        if isatty stdout
            command lsd --icon auto --icon-theme unicode --group-dirs first $argv
        else
            command ls $argv
        end
    end
end

hl.monitor({output="", mode="preferred", position="auto", scale=1})
hl.config({
    input={kb_layout="us"},
    general={gaps_in=4, gaps_out=8, border_size=2},
    decoration={rounding=5, blur={enabled=false}, shadow={enabled=false}},
    animations={enabled=false},
    misc={disable_hyprland_logo=true, disable_splash_rendering=true}
})
hl.on("hyprland.start",function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("swaybg -i /usr/share/backgrounds/crb-secureos/escritorio.png -m fill")
    hl.exec_cmd("waybar")
end)
local function app(key, command)
    hl.bind("SUPER + "..key,hl.dsp.exec_cmd(command))
end
app("Return","foot --title KeyFox fish")
app("D","fuzzel")
app("A","foot --title Aplicaciones /usr/local/lib/crb-secureos/crb-centro")
app("I","crb-ajustes-wayland")
app("O","foot --title OpenCode opencode")
app("F1","foot --title Aula crb-aula")
hl.bind("SUPER + SHIFT + Q",hl.dsp.window.close())
hl.bind("SUPER + F",hl.dsp.window.fullscreen())
for _,dir in ipairs({"left","right","up","down"}) do
    hl.bind("SUPER + "..dir,hl.dsp.focus({direction=dir}))
end
for n=1,9 do
    hl.bind("SUPER + "..n,hl.dsp.focus({workspace=n}))
    hl.bind("SUPER + SHIFT + "..n,hl.dsp.window.move({workspace=n}))
end

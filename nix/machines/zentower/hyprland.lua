hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "recording-5k", mode = "4992x3328@96", position = "1920x0", scale = 2.6 })

local function update_benq()
    local settings = { output = "DP-1", mode = "preferred", position = "0x0", scale = 2 }
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.name == "recording-5k" then
            settings.mirror = monitor.name
            break
        end
    end
    hl.monitor(settings)
end

update_benq()
hl.on("monitor.added", update_benq)
hl.on("monitor.removed", update_benq)

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("HYPRCURSOR_SIZE", "32")
hl.env("XCURSOR_SIZE", "32")

hl.config({
    xwayland = { force_zero_scaling = true },
    general = {
        gaps_out = 0,
        border_size = 0,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        blur = { enabled = true, size = 3, passes = 1, vibrancy = 0.1696 },
    },
    input = {
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
            tap_to_click = false,
            middle_button_emulation = false,
        },
    },
    misc = { middle_click_paste = false, disable_hyprland_logo = true, disable_splash_rendering = true },
})

hl.curve("easeOutCubic", { type = "bezier", points = { { 0.33, 1 }, { 0.68, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0 }, { 0.35, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 2.4, bezier = "easeOutCubic", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.8, bezier = "easeInOutCubic", style = "popin 94%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "easeOutCubic" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "easeInOutCubic", style = "slide" })

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl output create headless recording-5k")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme Adwaita")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Classic")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 32")
end)

local function bind(key, action)
    hl.bind("SUPER + " .. key, action)
end

bind("Return", hl.dsp.exec_cmd("alacritty"))
bind("Q", hl.dsp.window.close())
bind("M", hl.dsp.exec_cmd([[zenity --question --text="Do you wish to exit?" && hyprctl dispatch 'hl.dsp.exit()']]))
bind("S", hl.dsp.exec_cmd("grim"))
bind("F", hl.dsp.exec_cmd("zen"))
bind("E", hl.dsp.exec_cmd("nautilus"))
bind("R", hl.dsp.exec_cmd("wofi --show drun"))
bind("V", hl.dsp.window.float({ action = "toggle" }))
bind("SHIFT + F", hl.dsp.window.fullscreen())
bind("P", hl.dsp.window.pin())
bind("J", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + CTRL + mouse:272", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + ALT + mouse:272", hl.dsp.window.drag(), { mouse = true })

for key, direction in pairs({ left = "left", right = "right", up = "up", down = "down",
                              h = "left", l = "right", k = "up" }) do
    bind(key, hl.dsp.focus({ direction = direction }))
end

hl.bind("CTRL + left", hl.dsp.focus({ workspace = "-1" }))
hl.bind("CTRL + right", hl.dsp.focus({ workspace = "+1" }))
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    bind(key, hl.dsp.focus({ workspace = workspace }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

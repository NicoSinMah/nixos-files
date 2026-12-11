local mainMod = "SUPER"
local terminal = "kitty"
local music = "pear-desktop"

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XCURSOR_THEME", "AdoSetmawruu")
hl.env("XCURSOR_SIZE", "48")

hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@60",
    position = "0x0",
    scale = 1,
    cm = "auto",
})
hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@60",
    position = "1920x0",
    scale = 1,
    cm = "auto",
})

hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "altgr-intl",
        left_handed = false,
        follow_mouse = 1,
        touchpad = { natural_scroll = false },
        sensitivity = -0.2,
        resolve_binds_by_sym = true,
    },
    cursor = { no_hardware_cursors = true, zoom_factor = 1.0 },
    misc = {
        middle_click_paste = false,
        vrr = 0,
        disable_hyprland_logo = true,
    },
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
        layout = "default",
        allow_tearing = false,
        col = {
            active_border = {
                colors = { "rgb(24273A)" },
            },
            inactive_border = {
                colors = { "rgb(24273A)" },
            },
        },
    },
    group = {
        col = {
            border_active = {
                colors = { "rgb(24273A)" },
            },
            border_inactive = {
                colors = { "rgb(24273A)" },
            },
        },
        groupbar = {
            gradients = false,
            gradient_rounding = 7,
            indicator_height = 0,
            gradient_round_only_edges = true,
            col = { active = "rgb(6c7086)", inactive = "rgb(313244)" },
            font_family = "JetBrainsMono Nerd Font",
            font_size = 15,
            height = 20,
        },
    },
    decoration = {
        rounding = 0,
        blur = {
            enabled = false,
            size = 3,
            passes = 1,
            new_optimizations = true,
            vibrancy = 0.1696,
            ignore_opacity = true,
        },
        shadow = {
            enabled = false,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
    },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

hl.workspace_rule({ workspace = "special:terminal", no_border = true })

hl.on("workspace.created", function(ws)
    if ws.name ~= "special:terminal" or not ws.is_empty then return end
    hl.exec_cmd(terminal, { workspace = ws.name .. " silent" })
end)

local function bind(key, dispatcher, options)
    hl.bind(mainMod .. " + " .. key, dispatcher, options)
end

bind("RETURN", hl.dsp.exec_cmd(terminal))
bind("SHIFT + S", hl.dsp.exec_cmd("grim -c -g \"$(slurp -d)\" - | wl-copy -t image/png"))
hl.bind("PRINT", hl.dsp.exec_cmd("mkdir -p \"$HOME/Pictures/Screenshots\" && grim -c -o \"$(hyprctl monitors -j | jq -r '.[] | select(.focused == true).name')\" - | tee \"$HOME/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png\" | wl-copy -t image/png"))
bind("P", hl.dsp.exec_cmd("rofi -show drun -icon-theme Papirus -show-icons"))
bind("CTRL + Y", hl.dsp.exec_cmd("hyprctl dispatch exec '[workspace special:music silent] " .. music .. "'"))
bind("B", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))
bind("ALT + Z", hl.dsp.exec_cmd("save-gpu-recording"))
bind("SHIFT + V", hl.dsp.exec_cmd('kitty --class="com.adrephos.floating" -e clipse'))
hl.bind("CTRL + ALT + F", hl.dsp.exec_cmd("kitty -e fish -c yazi"))
hl.bind("CTRL + SHIFT + ESCAPE", hl.dsp.exec_cmd('kitty --class="com.adrephos.floating" -e btop'))
bind("SHIFT + G", hl.dsp.window.pin({ action = "toggle" }))
bind("Q", hl.dsp.window.close())
bind("SHIFT + C", hl.dsp.exec_cmd("hyprctl dispatch exit"))
bind("F", hl.dsp.window.float({ action = "toggle" }))
bind("M", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
bind("G", hl.dsp.group.toggle())
bind("CTRL + SHIFT + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
bind("CTRL + SHIFT + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
bind("CTRL + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
bind("CTRL + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }))
bind("SHIFT + E", hl.dsp.exec_cmd("wlogout"))
bind("N", hl.dsp.workspace.toggle_special("music"))
bind("SHIFT + N", hl.dsp.window.move({ workspace = "special:music" }))
bind("T", hl.dsp.exec_cmd([[notify-send "$(LC_TIME=ja_JP.UTF-8 date '+%Y年%m月%d日 (%a)')" "$(LC_TIME=ja_JP.UTF-8 date '+%H時%M分')" -a "日付と時刻"]]))
bind("comma", hl.dsp.workspace.toggle_special("terminal"))
bind("SHIFT + comma", hl.dsp.window.move({ workspace = "special:terminal" }))
bind("period", hl.dsp.workspace.toggle_special("magic"))
bind("SHIFT + period", hl.dsp.window.move({ workspace = "special:magic" }))
bind("TAB", hl.dsp.exec_cmd("hyprctl dispatch changegroupactive f"))
bind("SHIFT + TAB", hl.dsp.exec_cmd("hyprctl dispatch changegroupactive b"))
hl.bind("CTRL + SHIFT + SPACE", hl.dsp.exec_cmd("fcitx5-toggle"))
bind("SHIFT + B", hl.dsp.exec_cmd("toggle-bluetooth"))

local directions = { left = "left", right = "right", up = "up", down = "down" }
for key, direction in pairs(directions) do
    bind(key, hl.dsp.focus({ direction = direction }))
end
local vimDirections = { H = "left", L = "right", K = "up", J = "down" }
for key, direction in pairs(vimDirections) do
    bind(string.lower(key), hl.dsp.focus({ direction = direction }))
    bind("SHIFT + " .. key, hl.dsp.window.swap({ direction = direction }))
    bind("CTRL + " .. key, hl.dsp.window.move({ direction = direction, group_aware = true }))
end
local monitorDirections = { H = "l", L = "r", K = "u", J = "d" }
for key, direction in pairs(monitorDirections) do
    hl.bind("SUPER + ALT + SHIFT + " .. key, hl.dsp.exec_cmd("hyprctl dispatch movecurrentworkspacetomonitor " .. direction))
end
for key, workspace in pairs({ ["1"] = 1, ["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5, ["6"] = 6, ["7"] = 7, ["8"] = 8, ["9"] = 9, ["0"] = 10 }) do
    bind(key, hl.dsp.focus({ workspace = workspace }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

for _, key in ipairs({ "equal", "KP_ADD" }) do
    bind(key, hl.dsp.exec_cmd("hyprctl -q keyword cursor:zoom_factor $(hyprctl getoption cursor:zoom_factor -j | jq '.float * 1.1')"), { repeating = true })
end
for _, key in ipairs({ "minus", "KP_SUBTRACT" }) do
    bind(key, hl.dsp.exec_cmd("hyprctl -q keyword cursor:zoom_factor $(hyprctl getoption cursor:zoom_factor -j | jq '(.float * 0.9) | if . < 1 then 1 else . end')"), { repeating = true })
end
for _, key in ipairs({ "mouse_up", "mouse_down", "minus", "KP_SUBTRACT", "0" }) do
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.exec_cmd("hyprctl -q keyword cursor:zoom_factor 1"))
end
hl.bind("SUPER + mouse_down", hl.dsp.exec_cmd("hyprctl -q keyword cursor:zoom_factor $(hyprctl getoption cursor:zoom_factor -j | jq '.float * 1.1')"))
hl.bind("SUPER + mouse_up", hl.dsp.exec_cmd("hyprctl -q keyword cursor:zoom_factor $(hyprctl getoption cursor:zoom_factor -j | jq '(.float * 0.9) | if . < 1 then 1 else . end')"))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

for key, command in pairs({
    XF86AudioRaiseVolume = "volume-control up",
    XF86AudioLowerVolume = "volume-control down",
    XF86AudioMute = "volume-control mute",
    XF86AudioPlay = "playerctl play-pause",
    XF86AudioNext = "playerctl next",
    XF86AudioPrev = "playerctl previous",
    XF86AudioStop = "playerctl stop",
    XF86MonBrightnessUp = "brightnessctl set +5%",
    XF86MonBrightnessDown = "brightnessctl set 5%-",
}) do
    hl.bind(key, hl.dsp.exec_cmd(command), { repeating = true, locked = true })
end
hl.bind("SUPER + CTRL + minus", hl.dsp.exec_cmd("hyprctl dispatch sendshortcut Ctrl_Shift M class:discord"))
hl.bind("SUPER + CTRL + equal", hl.dsp.exec_cmd("hyprctl dispatch sendshortcut Ctrl_Shift D class:discord"))

hl.window_rule({
    name = "floating-class",
    match = { class = "^(com.adrephos.floating)" },
    float = true,
    size = "1200 700",
})
hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true,
})
hl.window_rule({
    name = "steam-main",
    match = { class = "^(steam)$", initial_title = "^(Steam)$" },
    tile = true,
    workspace = "4 silent",
})
hl.window_rule({
    name = "steam-dialogs",
    match = { class = "^(steam)$", initial_title = "^(?!Steam$).*" },
    float = true,
    workspace = "4 silent",
})
hl.window_rule({ name = "vesktop", match = { class = "^(vesktop)$" }, workspace = "1 silent" })
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "(?i)^picture[- ]in[- ]picture" },
    float = true,
    pin = true,
    size = "454 255",
    move = "monitor_w-454 (monitor_h/2)-(255/2)",
    keep_aspect_ratio = true,
})
hl.window_rule({
    name = "file-chooser",
    match = { title = "(?i)^(save|open) file(s)?|.* wants to (save|open)" },
    float = true,
    size = "1200 700",
})
hl.window_rule({
    name = "scrcpy",
    match = { class = "^(.scrcpy-wrapped)$" },
    tile = true,
    pin = true,
})
hl.window_rule({ name = "boosteroid", match = { class = "^(Boosteroid)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({ name = "migaku", match = { class = "(?i)^brave-.*-Default" }, workspace = "special:magic silent" })

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor AdoSetmawruu 48")
    hl.exec_cmd("sh -c 'sleep 5; hyprctl reload; hyprsunset &' ")
    hl.exec_cmd("awww-daemon --format xrgb")
    hl.exec_cmd("wper")
    hl.exec_cmd("sh -c 'sleep 10; wper &' ")
    hl.exec_cmd("waybar")
    hl.exec_cmd("udiskie")
    hl.exec_cmd("awatcher")
    hl.exec_cmd("clipse -listen")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("sh -c 'sleep 10; check-ram &' ")
    hl.exec_cmd("sh -c 'sleep 10; scrcpy-prompt &' ")
    hl.exec_cmd("sh -c 'sleep 10; start-gpu-recording &' ")
    hl.exec_cmd("sh -c 'sleep 5; profile &' ")
    hl.exec_cmd("sh -c 'sleep 10; temperature &' ")
    hl.exec_cmd("sh -c 'sleep 10; monitor-change &' ")
    hl.exec_cmd("dbus-update-activation-environment --systemd HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("sh -c 'sleep 10; rclone cmount gdrive:/ ~/drive/gdrive/ &' ")
    hl.exec_cmd("vesktop", { workspace = "1 silent" })
    hl.exec_cmd(music, { workspace = "special:music silent" })
end)

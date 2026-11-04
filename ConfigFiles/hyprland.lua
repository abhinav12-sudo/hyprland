-----------------------
---- PYWAL COLORS  ----
-----------------------
-- The old `source = ~/.cache/wal/colors-hyprland` can't be used in Lua,
-- so we read that file and pull out the `$colorN = value` lines.

local function load_pywal(path)
    local colors = {}
    local full = (path:gsub("^~", os.getenv("HOME") or ""))
    local f = io.open(full, "r")
    if f then
        for line in f:lines() do
            local k, v = line:match("^%$(%w+)%s*=%s*(.-)%s*$")
            if k then colors[k] = v end
        end
        f:close()
    end
    return colors
end

local wal = load_pywal("~/.cache/wal/colors-hyprland")
local color2 = wal.color2 or "rgba(33ccffee)" -- fallbacks if pywal hasn't run yet
local color7 = wal.color7 or "rgba(ffffffee)"


------------------
---- MONITORS ----
------------------

local main_monitor   = "eDP-1"
local second_monitor = "eDP-1"

hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

local mainMod = "SUPER" -- Sets "Windows" key as main modifier


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "nautilus -w"
local app_launcher = "pgrep -x rofi >/dev/null 2>&1 && killall rofi || rofi -config launcher-config.rasi -show drun -i"
local music_player = "pear-desktop"

local clipboard_copy = [[rofi -config simple-config.rasi ]]
    .. [[-theme-str 'entry { placeholder: "Search Clipboard"; }' ]]
    .. [[-theme-str 'textbox-prompt-colon { str: "󱘞";  }' ]]
    .. [[-selected-row 0 ]]
    .. [[-show-icons -modi clipboard:/home/Abhi/scripts/cliphist-rofi-img.sh -show clipboard]]

local clipboard_delete = [[cliphist list | rofi -config simple-config.rasi ]]
    .. [[-theme-str 'entry { placeholder: "Delete from Clipboard"; width: 300px;}' ]]
    .. [[-theme-str 'textbox-prompt-colon { str: "󱘠 ";  }' ]]
    .. [[-selected-row 0 ]]
    .. [[-dmenu -display-columns 2 | cliphist delete]]


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar & swaync & hyprsunset & hypridle") -- Base "DE" apps
    hl.exec_cmd("firefox")
    hl.exec_cmd("awww-daemon")                              -- wallpaper daemon
    hl.exec_cmd("xrdb -merge ~/.Xresources")                -- Merging Xresources
    hl.exec_cmd("wl-paste --type image --watch cliphist store") -- Cliphist listener
    hl.exec_cmd("wl-paste --type text --watch cliphist store")  -- Cliphist listener
    hl.exec_cmd("kitty --title=sterminal")                  -- Silent floating terminal in special workspace
    hl.exec_cmd("[workspace 2 silent] code --class vs-code")
    hl.exec_cmd("[workspace 1 silent] kitty --class terminal")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("WLR_DRM_NO_ATOMIC", "1")
hl.env("CLIPHIST_MAX_ITEM", "100") -- Max items for clipboard history


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 1,

        col = {
            active_border   = color2,
            inactive_border = color2,
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 5,
        rounding_power = 2,

        active_opacity   = 0.75,
        inactive_opacity = 0.65,

        shadow = {
            enabled      = true,
            range        = 2,
            render_power = 3,
            color        = color2,
        },

        blur = {
            enabled    = true,
            size       = 6,
            passes     = 2,
            noise      = 0.02,
            brightness = 0.9,
        },
    },

    animations = {
        enabled = true,
    },

    gestures = {
        workspace_swipe_distance           = 300,
        workspace_swipe_cancel_ratio       = 0.2,
        workspace_swipe_min_speed_to_force = 20,
        workspace_swipe_create_new         = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
})

-- Curves (default set + custom set)
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1.0}  } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

hl.curve("bounce",  { type = "bezier", points = { {0.34, 1.56}, {0.64, 1}   } })
hl.curve("snappy",  { type = "bezier", points = { {0.16, 1},    {0.3, 1}    } })
hl.curve("smooth",  { type = "bezier", points = { {0.25, 0.1},  {0.25, 1}   } })
hl.curve("elastic", { type = "bezier", points = { {0.68, -0.6}, {0.32, 1.6} } })

-- Animations. Your .conf defined two `animations` blocks where the second
-- overrode the first, so this is the merged, effective result.
hl.animation({ leaf = "global",           enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",           enabled = true, speed = 10,   bezier = "smooth" })
hl.animation({ leaf = "windows",          enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 6,    bezier = "bounce",  style = "popin 60%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 6,    bezier = "snappy",  style = "slide bottom" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 5,    bezier = "elastic" })
hl.animation({ leaf = "fadeIn",           enabled = true, speed = 6,    bezier = "smooth" })
hl.animation({ leaf = "fadeOut",          enabled = true, speed = 5,    bezier = "smooth" })
hl.animation({ leaf = "fade",             enabled = true, speed = 6,    bezier = "smooth" })
hl.animation({ leaf = "layers",           enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 5,    bezier = "bounce",  style = "slide" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 4,    bezier = "snappy",  style = "fade" })
hl.animation({ leaf = "fadeLayersIn",     enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut",    enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 7,    bezier = "snappy",  style = "slidefade 30%" })
hl.animation({ leaf = "workspacesIn",     enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6,    bezier = "snappy",  style = "slidevert" })

-- Workspace specific monitor setup
hl.workspace_rule({ workspace = "1",  monitor = second_monitor })
hl.workspace_rule({ workspace = "2",  monitor = main_monitor })
hl.workspace_rule({ workspace = "3",  monitor = main_monitor })
hl.workspace_rule({ workspace = "4",  monitor = main_monitor })
hl.workspace_rule({ workspace = "5",  monitor = main_monitor })
hl.workspace_rule({ workspace = "6",  monitor = main_monitor })
hl.workspace_rule({ workspace = "7",  monitor = main_monitor })
hl.workspace_rule({ workspace = "8",  monitor = second_monitor })
hl.workspace_rule({ workspace = "9",  monitor = second_monitor })
hl.workspace_rule({ workspace = "10", monitor = second_monitor })

-- Workspace swipe
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,es",
        kb_variant = ",deadtilde",

        numlock_by_default = true,
        follow_mouse       = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

-- Important apps
hl.bind(mainMod .. " + W",         hl.dsp.window.close())
hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd('xdg-open "https://"')) -- open default browser
hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + F",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd("~/scripts/wallpaper_selector.sh"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("~/scripts/pywal_global_update.sh"))
hl.bind(mainMod .. " + P",         hl.dsp.exec_cmd(music_player))
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + code:20",   hl.dsp.exec_cmd("gradtemp tgl"))                -- KEY: Forward slash
hl.bind(mainMod .. " + code:51",   hl.dsp.exec_cmd(terminal .. " -e btop"))        -- KEY: Opening square bracket

-- Base/Utils
hl.bind("ALT + space",             hl.dsp.exec_cmd(app_launcher))                  -- rofi app launcher
hl.bind(mainMod .. " + space",     hl.dsp.exec_cmd("~/scripts/keyboard_layout_switch.sh"))
hl.bind(mainMod .. " + code:49",   hl.dsp.exec_cmd("swaync-client -t -sw"))        -- KEY: `
hl.bind(mainMod .. " + ALT + F",   hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("~/scripts/rofi-powermenu.sh"))
hl.bind(mainMod .. " + M",         hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + N",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("killall -SIGUSR1 waybar"))     -- Toggles waybar on and off

-- Rofi
hl.bind(mainMod .. " + V",         hl.dsp.exec_cmd(clipboard_copy))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(clipboard_delete))
hl.bind(mainMod .. " + S",         hl.dsp.exec_cmd("~/scripts/sink_selector.sh"))

-- Screenshots!
hl.bind("PRINT",         hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m region"))

-- Move focus
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Move windows
hl.bind(mainMod .. " + CTRL + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + j", hl.dsp.window.move({ direction = "down" }))

-- Resize windows
hl.bind(mainMod .. " + ALT + h", hl.dsp.window.resize({ x = -30, y = 0,   relative = true }))
hl.bind(mainMod .. " + ALT + l", hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }))
hl.bind(mainMod .. " + ALT + k", hl.dsp.window.resize({ x = 0,   y = -30, relative = true }))
hl.bind(mainMod .. " + ALT + j", hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }))
hl.bind(mainMod .. " + SHIFT + mouse:272", hl.dsp.window.resize(), { mouse = true })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind("ALT + TAB",           hl.dsp.focus({ workspace = "previous" }))
hl.bind(mainMod .. " + tab",   hl.dsp.window.move({ workspace = "previous" }))

-- Special workspaces (scratchpad)
hl.bind(mainMod .. " + Z",         hl.dsp.workspace.toggle_special("s"))
hl.bind(mainMod .. " + X",         hl.dsp.workspace.toggle_special("u"))
hl.bind(mainMod .. " + C",         hl.dsp.workspace.toggle_special("ss"))
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "special:u" }))

-- Toggle monitors (enable/disable)
hl.bind(mainMod .. " + SHIFT + F1", hl.dsp.exec_cmd("~/scripts/toggle_monitor.sh " .. main_monitor))
hl.bind(mainMod .. " + SHIFT + F2", hl.dsp.exec_cmd("~/scripts/toggle_monitor.sh " .. second_monitor))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Toggle float/pin state on selected window
hl.bind(mainMod .. " + mouse:274",           hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + mouse:274",   hl.dsp.window.pin({ action = "toggle" }))

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind(mainMod .. " + Up",     hl.dsp.exec_cmd("brightnessctl s 10%+"), { locked = true, repeating = true })
hl.bind(mainMod .. " + Down",   hl.dsp.exec_cmd("brightnessctl s 10%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Small helper so each rule gets a unique name automatically
local rule_id = 0
local function wr(match, props)
    rule_id = rule_id + 1
    props.name  = "rule-" .. rule_id
    props.match = match
    hl.window_rule(props)
end

local function lr(match, props)
    rule_id = rule_id + 1
    props.name  = "layer-rule-" .. rule_id
    props.match = match
    hl.layer_rule(props)
end

---- Setup for special workspaces and apps tied to them
local uspecial_apps = "(qalculate-gtk|KeePassXC)"

-- Apps to move to special workspaces
wr({ class = uspecial_apps }, { workspace = "special:u" })
wr({ title = "sterminal" },   { workspace = "special:s silent" })

-- Make them float in special workspaces
wr({ class = uspecial_apps }, { tag = "+floating" })
wr({ title = "sterminal" },   { tag = "+floating" })

-- Sizes when floating + centered
wr({ title = "sterminal" },        { tag = "+size_70_70" })
wr({ title = "sterminal" },        { tag = "+centered" })
wr({ class = "(qalculate-gtk)" },  { tag = "+size_40_60" })
wr({ class = "(qalculate-gtk)" },  { tag = "+centered" })
wr({ class = "(KeePassXC)", title = "(^.*\\s-\\sKeePassXC$)" }, { tag = "+size_60_60" })
wr({ class = "(KeePassXC)", title = "(^.*\\s-\\sKeePassXC$)" }, { tag = "+centered" })

-- Rules when an app is opened directly in the special workspace
wr({ workspace = "special:u" }, { tag = "+floating" })
wr({ workspace = "special:s" }, { tag = "+floating" })
wr({ workspace = "special:s", class = "(kitty)" }, { opacity = "0.8 override" })
wr({ workspace = "special:s", class = "(kitty)" }, { tag = "+centered" })
wr({ workspace = "special:s", class = "(kitty)" }, { tag = "+size_70_70" })

-- Custom apps I want to float regardless of the workspace
wr({ class = "(org.gnome.Nautilus|org.pulseaudio.pavucontrol|zenity|yad|Turtle-wow|net.davidotek.pupgui2|AppImageLauncher|remove)" },
   { tag = "+floating" })

-- Custom apps I want to use specific sizes when floating
wr({ class = "(org.pulseaudio.pavucontrol)" }, { tag = "+size_40_60" })

-- Floating tags and rules
wr({ tag = "floating" }, { float = true })
wr({ tag = "centered" }, { center = true })

wr({ tag = "size_40_60" }, { size = "monitor_w*0.4 monitor_h*0.6" })
wr({ tag = "size_60_60" }, { size = "monitor_w*0.6 monitor_h*0.6" })
wr({ tag = "size_70_70" }, { size = "monitor_w*0.7 monitor_h*0.7" })

-- Full opacity on pinned windows!
wr({ pin = true }, { opacity = "1.0 override" })
wr({ pin = true }, { persistent_size = true })
wr({ pin = true }, { border_size = 1 })
wr({ pin = true }, { border_color = color7 })

-- Picture-in-picture floating/pin setup
wr({ class = "firefox", title = "(^Picture-in-Picture$)" }, { float = true })
wr({ class = "firefox", title = "(^Picture-in-Picture$)" }, { pin = true })

-- Flameshot quirks
wr({ class = "(flameshot)" }, { workspace = "special:ss" })
wr({ class = "(flameshot)" }, { stay_focused = true })
wr({ class = "(flameshot)" }, { fullscreen = true })

-- Opacity overrides
wr({ class = "(Rofi|com.stremio.stremio|stremio-enhanced)" }, { opacity = "1.0 override" })
wr({ title = "(.*)(-\\s)(You[tT]ube|Twitch)(.*)" },           { opacity = "1.0 override" })
wr({ title = "(Netflix)" },                                   { opacity = "1.0 override" })
wr({ class = "firefox", title = "(^Picture-in-Picture$)" },   { opacity = "1.0 override" })
wr({ class = "(UnrealEditor-?.*)" },                          { opacity = "1.0 override" })
wr({ class = "(steam_app_.*)" },                              { opacity = "1.0 override" })
wr({ class = "(gamescope)" },                                 { opacity = "1.0 override" })

-- Unreal quirks
wr({ class = "(UnrealEditor-?.*)" }, { no_initial_focus = true })
wr({ class = "(UnrealEditor-?.*)" }, { suppress_event = "activate" })
wr({ class = "(UnrealEditor-?.*)" }, { render_unfocused = true })

-- Zoom quirks
wr({ class = "(zoom)" }, { no_initial_focus = true })
wr({ class = "(zoom)" }, { suppress_event = "activate" })

-- Apps tied to specific workspaces
wr({ class = "(firefox)" },                                   { workspace = "1" })
wr({ class = "(code)" },                                      { workspace = "2" })
wr({ class = "(obsidian)" },                                  { workspace = "3" })
wr({ class = "(sioyek)" },                                    { workspace = "4" })
wr({ class = "(calibre-gui)" },                               { workspace = "4" })
wr({ class = "(com.stremio.stremio|stremio-enhanced)" },      { workspace = "5" })
wr({ class = "(heroic|com.hypixel.HytaleLauncher|CurseForge)" }, { workspace = "6" })
wr({ class = "(steam)", title = "(Steam|Friends List)" },     { workspace = "6" })
wr({ class = "(steam_app_.*|gamescope)", title = "(^.+$)" },  { workspace = "7" })
wr({ title = "(Battle.net\\s?.*)" },                          { workspace = "6" })
wr({ class = "(hl2_linux)" },                                 { workspace = "7" })
wr({ class = "(Minecraft\\s\\d\\.\\d+\\.\\d+)" },             { workspace = "7" })
wr({ class = "(HytaleClient)" },                              { workspace = "7" })
wr({ title = "(com.github.th_ch.youtube_music)" },            { workspace = "8" })

-- Rules for nameless launcher's tray icons
wr({ class = "(steam_app_.*)", title = "(^$)" }, { workspace = "6" })
wr({ class = "(steam_app_.*)", title = "(^$)" }, { size = "20 20" })

-- Rofi effects
wr({ class = "rofi" }, { stay_focused = true })
wr({ class = "rofi" }, { dim_around = true })

-- cava
wr({ class = "^(cava)$" }, { workspace = "3" })

-- Layer rules
lr({ namespace = "rofi" },                  { dim_around = true })
lr({ namespace = "rofi" },                  { animation = "popin" })
lr({ namespace = "swaync-control-center" }, { dim_around = true })
lr({ namespace = "swaync-control-center" }, { animation = "slide" })
lr({ namespace = "rofi" },                  { blur = true })
lr({ namespace = "swaync-control-center" }, { blur = true })
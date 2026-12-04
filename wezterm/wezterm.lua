local wezterm = require "wezterm";


local act = wezterm.action
local config = {}

config.font = wezterm.font_with_fallback({ {
    family = "PlemolJP Console",
    weight = "Medium"
}, {
    family = "HackGen",
    weight = "Regular"
}, {
    family = "UDEV Gothic",
    weight = "Regular"
}, {
    family = "MS Gothic"
} })

config.font_size = 14.0
config.hide_tab_bar_if_only_one_tab = true


config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 480
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"

-- https://wezfurlong.org/wezterm/colorschemes/index.html
config.color_scheme = "Andromeda"

config.window_decorations = "RESIZE"

config.inactive_pane_hsb = {
    saturation = 0.2,
    brightness = 0.25,
}


config.disable_default_key_bindings = true
config.use_ime = true
config.default_prog = { "cmd.exe" }
config.default_cwd = os.getenv("USERPROFILE") .. "\\Desktop"

-- https://wezterm.org/config/lua/config/quick_select_patterns.html
config.quick_select_patterns = {
    '[-a-zA-Z0-9]{4,}',
}

config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 2000 }

-- https://wezterm.org/config/lua/keyassignment/index.html#available-key-assignments
config.keys = { {
    key = "h",
    mods = "ALT",
    action = act.AdjustPaneSize { "Left", 5 },
}, {
    key = "l",
    mods = "ALT",
    action = act.AdjustPaneSize { "Right", 5 },
}, {
    key = "v",
    mods = "LEADER",
    action = act {
        PasteFrom = "Clipboard"
    }
}, {
    key = "c",
    mods = "LEADER",
    action = act {
        CopyTo = "Clipboard"
    }
}, {
    key = "Space",
    mods = "LEADER",
    action = act.QuickSelect
}, {
    key = "w",
    mods = "CTRL|LEADER",
    action = act {
        CloseCurrentTab = { confirm = true }
    }
}, {
    key = "5",
    mods = "LEADER",
    action = act {
        SplitHorizontal = { domain = "CurrentPaneDomain" }
    }
}, {
    key = "h",
    mods = "LEADER",
    action = act {
        ActivatePaneDirection = "Left"
    },
}, {
    key = "l",
    mods = "LEADER",
    action = act {
        ActivatePaneDirection = "Right"
    },
}, {
    key = "t",
    mods = "LEADER",
    action = act {
        SpawnTab = "CurrentPaneDomain"
    }
}, {
    key = "0",
    mods = "LEADER|CTRL",
    action = act.ResetFontSize
}, {
    key = "l",
    mods = "LEADER|CTRL",
    action = act {
        ActivateTabRelative = 1
    }
}, {
    key = "h",
    mods = "LEADER|CTRL",
    action = act {
        ActivateTabRelative = -1
    }
}, {
    -- https://wezterm.org/config/lua/keyassignment/CopyMode/
    key = "u",
    mods = "LEADER",
    action = wezterm.action_callback(function(window, pane)
        window:perform_action(act.ActivateCopyMode, pane)
        window:perform_action(act.CopyMode("MoveUp"), pane)
        window:perform_action(act.CopyMode("MoveUp"), pane)
        window:perform_action(act.CopyMode("MoveToStartOfLineContent"), pane)
    end),
}, {
    key = "f",
    mods = "LEADER",
    action = wezterm.action_callback(function(window, pane)
        window:perform_action(
            act.SplitHorizontal({
                domain = "CurrentPaneDomain",
                args = { "xefm" },
            }),
            pane
        )
    end),
}, {
    key = "f",
    mods = "LEADER|CTRL",
    action = act.SpawnCommandInNewTab({
        domain = "CurrentPaneDomain",
        args = { "xefm" },
    }),
} }

config.mouse_bindings = { {
    -- Bind 'Up' event of CTRL-Click to open hyperlinks
    event = {
        Up = {
            streak = 1,
            button = "Left"
        }
    },
    mods = "CTRL",
    action = act.OpenLinkAtMouseCursor
}, {
    -- Scrolling up while holding CTRL increases the font size
    event = {
        Down = {
            streak = 1,
            button = {
                WheelUp = 1
            }
        }
    },
    mods = "CTRL",
    action = act.IncreaseFontSize
}, {
    -- Scrolling down while holding CTRL decreases the font size
    event = {
        Down = {
            streak = 1,
            button = {
                WheelDown = 1
            }
        }
    },
    mods = "CTRL",
    action = act.DecreaseFontSize
} }

local mux = wezterm.mux

wezterm.on("gui-startup", function(cmd)
    local _, pane, window = mux.spawn_window(cmd or {})
    window:gui_window():maximize()
    wezterm.sleep_ms(500)
    pane:send_text("nu --experimental-options=native-clip")

    local right_pane = pane:split({
        direction = "Right",
        args = { "pwsh.exe" },
    })

    pane:activate()
end)

wezterm.on('window-focus-changed', function(window, pane)
    local overrides = window:get_config_overrides() or {}
    if window:is_focused() then
        overrides.colors = nil
    else
        overrides.colors = {
            foreground = '#666666',
            background = '#14161b',
        }
    end
    window:set_config_overrides(overrides)
end)

return config

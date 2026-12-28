-- Cross-platform WezTerm config matching Solarized Osaka (Windows, macOS, Linux)
local wezterm = require("wezterm")
local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil
local is_macos = wezterm.target_triple:find("darwin") ~= nil

-- Shell defaults
if is_windows then
	config.default_prog = { "powershell.exe", "-NoLogo" }
end

-- Font (JetBrainsMono Nerd Font)
config.font = wezterm.font_with_fallback({
	"JetBrainsMono Nerd Font",
	"Cascadia Code",
	"Consolas",
	"Menlo",
})
config.font_size = is_macos and 14.0 or 12.5
config.line_height = 1.15
config.harfbuzz_features = { "calt=1", "clig=1", "liga=1" }

-- Official Solarized Osaka Dark palette (from craftzdog/solarized-osaka.nvim)
config.colors = {
	foreground = "#839395",
	background = "#001419",
	cursor_bg = "#839395",
	cursor_border = "#839395",
	cursor_fg = "#001419",
	selection_bg = "#1a6397",
	selection_fg = "#839395",

	ansi = { "#001419", "#db302d", "#849900", "#b28500", "#268bd3", "#d23681", "#29a298", "#9eabac" },
	brights = { "#001419", "#db302d", "#849900", "#b28500", "#268bd3", "#d23681", "#29a298", "#839395" },

	tab_bar = {
		background = "#001419",
		inactive_tab_edge = "#002c38",
		active_tab = { bg_color = "#001419", fg_color = "#268bd3" },
		inactive_tab = { bg_color = "#002c38", fg_color = "#586e75" },
		inactive_tab_hover = { bg_color = "#002c38", fg_color = "#268bd3" },
		new_tab = { bg_color = "#001419", fg_color = "#268bd3" },
		new_tab_hover = { bg_color = "#002c38", fg_color = "#268bd3" },
	},
}

-- Clean translucent look per OS
config.window_background_opacity = 0.90
if is_windows then
	config.win32_system_backdrop = "Acrylic"
elseif is_macos then
	config.macos_window_background_blur = 20
end
config.window_decorations = "RESIZE"
config.window_padding = {
	left = 10,
	right = 10,
	top = 8,
	bottom = 6,
}

-- Minimal tab bar (auto-hides when only one tab is open)
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false

-- Smooth rendering & performance
config.max_fps = 120
config.animation_fps = 60
config.audible_bell = "Disabled"
config.scrollback_lines = 10000
config.term = "xterm-256color"

-- Pane splitting keys for agentic coding (Neovim on left, AI agent on right)
config.keys = {
	{ key = "d", mods = "CTRL|SHIFT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "e", mods = "CTRL|SHIFT", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "h", mods = "ALT|SHIFT", action = wezterm.action.ActivatePaneDirection("Left") },
	{ key = "l", mods = "ALT|SHIFT", action = wezterm.action.ActivatePaneDirection("Right") },
	{ key = "k", mods = "ALT|SHIFT", action = wezterm.action.ActivatePaneDirection("Up") },
	{ key = "j", mods = "ALT|SHIFT", action = wezterm.action.ActivatePaneDirection("Down") },
	{ key = "z", mods = "CTRL|SHIFT", action = wezterm.action.TogglePaneZoomState },
}

return config

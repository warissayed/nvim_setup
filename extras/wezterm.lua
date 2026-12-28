-- Cross-platform WezTerm config matching craftzdog's "Solarized Dark - Vivid" theme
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

-- Exact craftzdog "Solarized Dark - Vivid" palette (from craftzdog/dotfiles ghostty theme)
config.colors = {
	foreground = "#91a8aa",
	background = "#031219",
	cursor_bg = "#91a8aa",
	cursor_border = "#91a8aa",
	cursor_fg = "#002831",
	selection_bg = "#002831",
	selection_fg = "#9fb2b2",

	ansi = { "#002831", "#f86265", "#94b109", "#d49a0a", "#529ef9", "#f8579a", "#32b9aa", "#f0ebdc" },
	brights = { "#6e8b95", "#fb5c41", "#6e8b95", "#7895a0", "#91a8aa", "#8987d3", "#9fb2b2", "#fdf7e7" },

	tab_bar = {
		background = "#031219",
		inactive_tab_edge = "#002831",
		active_tab = { bg_color = "#031219", fg_color = "#529ef9" },
		inactive_tab = { bg_color = "#002831", fg_color = "#6e8b95" },
		inactive_tab_hover = { bg_color = "#002831", fg_color = "#529ef9" },
		new_tab = { bg_color = "#031219", fg_color = "#529ef9" },
		new_tab_hover = { bg_color = "#002831", fg_color = "#529ef9" },
	},
}

-- Clean translucent look matching craftzdog's Ghostty (opacity 0.8 + blur)
config.window_background_opacity = 0.85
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

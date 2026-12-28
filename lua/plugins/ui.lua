local icons = UserIcons
local lualine_utils = require("utils.lualine")

-- Colorscheme: Solarized Osaka (vivid + transparent)
require("solarized-osaka").setup({
	style = "vivid",
	transparent = true,
	terminal_colors = true,
	styles = {
		comments = { italic = true },
		keywords = { italic = false },
		sidebars = "transparent",
		floats = "transparent",
	},
})
vim.cmd.colorscheme("solarized-osaka")

-- Icons (mini.icons replaces nvim-web-devicons)
require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Minimal craftzdog tabline (only shown when > 1 tab is open)
require("utils.tabline").setup()
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('utils.tabline').render()"

-- Snacks: explorer sidebar tree, dashboard, picker, notifier, indent guides, statuscolumn, words, lazygit
require("snacks").setup({
	indent = { enabled = true },
	scroll = { enabled = false },
	explorer = {
		enabled = true,
		replace_netrw = true,
	},
	dashboard = {
		enabled = true,
		preset = {
			keys = {
				{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
				{ icon = "󰙅 ", key = "e", desc = "File Tree", action = ":lua Snacks.explorer()" },
				{ icon = " ", key = "g", desc = "Live Grep", action = ":lua Snacks.picker.grep()" },
				{ icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
				{ icon = "󰚩 ", key = "a", desc = "Antigravity CLI (agy)", action = ":lua require('utils.antigravity').toggle_float()" },
				{ icon = " ", key = "l", desc = "Lazygit", action = ":lua require('utils.lazygit').open()" },
				{ icon = " ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
				{ icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy" },
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
	},
	picker = {
		enabled = true,
		sources = {
			files = { hidden = true },
			grep = { hidden = true },
			explorer = {
				hidden = true,
				ignored = true,
				auto_close = false,
				layout = {
					layout = { position = "left", width = 34 },
				},
			},
		},
		layouts = {
			default = { layout = { width = 0.9, height = 0.9 } },
		},
	},
	notifier = { enabled = true, timeout = 3000 },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	lazygit = {
		enabled = true,
		configure = true,
		theme = {
			activeBorderColor = { fg = "WarningMsg", bold = true },
		},
	},
})

-- Floating centered cmdline (Neovim 0.11 counterpart to craftzdog's tiny-cmdline + ui2)
require("noice").setup({
	cmdline = {
		enabled = true,
		view = "cmdline_popup",
	},
	messages = { enabled = false }, -- Let snacks.notifier handle messages cleanly
	notify = { enabled = false },
	popupmenu = { enabled = false }, -- Let blink.cmp handle cmdline menu
	lsp = {
		progress = { enabled = false },
		hover = { enabled = false },
		signature = { enabled = false },
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = false,
			["vim.lsp.util.stylize_markdown"] = false,
		},
	},
	presets = {
		command_palette = true,
		long_message_to_split = true,
	},
})

-- Which-key (helpful cheat sheet when switching from VS Code)
require("which-key").setup({
	preset = "helix",
	delay = 350,
	spec = {
		{ "<leader>a", group = "ai / antigravity (agy)" },
		{ "<leader>c", group = "code / lsp" },
		{ "<leader>d", group = "diff / codediff" },
		{ "<leader>g", group = "git" },
		{ "<leader>x", group = "trouble / diagnostics" },
		{ "<leader>y", group = "yank ref (for agents)" },
		{ ";", group = "picker / git / quick" },
		{ "s", group = "splits / explorer" },
	},
})

-- Trouble diagnostics panel
require("trouble").setup({
	focus = true,
})

-- Statusline
require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
		disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
		refresh = {
			events = {
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
				"RecordingEnter",
				"RecordingLeave",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			lualine_utils.root_dir(),
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{
				lualine_utils.pretty_path({
					length = 0,
					relative = "cwd",
					modified_hl = "MatchParen",
					directory_hl = "",
					filename_hl = "Bold",
					modified_sign = "",
					readonly_icon = " 󰌾 ",
				}),
			},
		},
		lualine_x = {
			lualine_utils.macro_recording(),
			{
				"diagnostics",
				symbols = {
					error = icons.diagnostics.Error,
					warn = icons.diagnostics.Warn,
					info = icons.diagnostics.Info,
					hint = icons.diagnostics.Hint,
				},
			},
			{
				"diff",
				symbols = {
					added = icons.git.added,
					modified = icons.git.modified,
					removed = icons.git.removed,
				},
				source = function()
					local gs = vim.b.gitsigns_status_dict
					if gs then
						return {
							added = gs.added,
							modified = gs.changed,
							removed = gs.removed,
						}
					end
				end,
			},
		},
		lualine_y = {
			{ "progress", separator = " ", padding = { left = 1, right = 1 } },
		},
		lualine_z = {
			{ "location", padding = { left = 1, right = 1 } },
		},
	},
})

-- Floating filename badge per split
require("incline").setup({
	window = {
		margin = { vertical = 0, horizontal = 1 },
		zindex = 10,
	},
	hide = {
		cursorline = "smart",
	},
	render = function(props)
		local name = vim.api.nvim_buf_get_name(props.buf)
		local filename = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"
		if vim.bo[props.buf].modified then
			filename = "[+] " .. filename
		end
		local ok, mini_icons = pcall(require, "mini.icons")
		local icon, hl = "", "Normal"
		if ok then
			icon, hl = mini_icons.get("file", filename)
		end
		return { { icon, group = hl }, { " " }, { filename } }
	end,
})

-- CodeDiff (visual git diff explorer for reviewing AI agent changes)
local ok_cd, codediff = pcall(require, "codediff")
if ok_cd then
	pcall(codediff.setup, {
		explorer = {
			width = 50,
			auto_open_on_cursor = true,
			view_mode = "tree",
			line_stats = { enabled = true },
		},
		diff = {
			compact = true,
			compact_context_lines = 8,
			compact_sync_folds = true,
		},
	})
end

-- Diagnostic styling
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
		format = function(diagnostic)
			if diagnostic.source and diagnostic.code then
				return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
			elseif diagnostic.source then
				return string.format("%s (%s)", diagnostic.message, diagnostic.source)
			end
			return diagnostic.message
		end,
	},
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
			[vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
			[vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
			[vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
		},
	},
})

-- Completion: blink.cmp (fast, auto-docs, built-in snippets, cmdline menu)
require("blink.cmp").setup({
	snippets = {
		preset = "default",
	},
	completion = {
		accept = {
			auto_brackets = { enabled = true },
		},
		menu = {
			border = "rounded",
			draw = {
				treesitter = { "lsp" },
			},
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
			window = { border = "rounded" },
		},
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
	},
	cmdline = {
		enabled = true,
		keymap = {
			preset = "cmdline",
			["<Right>"] = false,
			["<Left>"] = false,
		},
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = true },
		},
	},
	keymap = {
		preset = "enter",
		["<C-y>"] = { "select_and_accept" },
	},
	appearance = {
		kind_icons = UserIcons.kinds,
	},
})

-- Auto-pairs
require("mini.pairs").setup({
	modes = { insert = true, command = true, terminal = false },
})

-- Mini.diff (inline hunk diff overlay, pairs with gitsigns & codediff)
require("mini.diff").setup({
	mappings = {
		goto_next = "]c",
		goto_prev = "[c",
	},
})

-- TODO / FIXME / NOTE highlights
require("todo-comments").setup()

-- Git integration
require("gitsigns").setup()
require("gitlinker").setup()

-- Formatting (conform.nvim replaces archived null-ls)
local jsFormatter = { "oxfmt", "prettierd", "prettier", stop_after_first = true }
require("conform").setup({
	default_format_opts = {
		timeout_ms = 3000,
		async = false,
		quiet = false,
		lsp_format = "fallback",
	},
	formatters_by_ft = {
		javascript = jsFormatter,
		typescript = jsFormatter,
		javascriptreact = jsFormatter,
		typescriptreact = jsFormatter,
		json = jsFormatter,
		jsonc = jsFormatter,
		css = jsFormatter,
		scss = jsFormatter,
		less = jsFormatter,
		html = jsFormatter,
		markdown = jsFormatter,
		["markdown.mdx"] = jsFormatter,
		yaml = jsFormatter,
		graphql = jsFormatter,
		-- C / C++ (CPP-DSA)
		c = { "clang-format" },
		cpp = { "clang-format" },
		-- Python
		python = { "ruff_format", "black", stop_after_first = true },
		-- Go
		go = { "goimports", "gofumpt" },
		-- Rust
		rust = { "rustfmt" },
		-- Zig (uses built-in zig fmt via LSP fallback or zig fmt)
		zig = { "zigfmt" },
		-- Lua
		lua = { "stylua" },
		-- Shell
		sh = { "shfmt" },
		bash = { "shfmt" },
	},
	formatters = {
		oxfmt = {
			require_cwd = true,
		},
	},
	format_on_save = function(bufnr)
		if vim.b[bufnr].disable_autoformat then
			return
		end
		return {
			timeout_ms = 800,
			lsp_format = "fallback",
		}
	end,
})

-- Inline hex / rgb / hsl color swatches
if vim.lsp.document_color and vim.lsp.document_color.enable then
	pcall(vim.lsp.document_color.enable, false)
end
require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_short_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_hsl_without_function = true,
	enable_ansi = true,
	enable_var_usage = true,
	enable_tailwind = true,
})

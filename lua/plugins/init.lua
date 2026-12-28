-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
		}, true, {})
		return
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		-- Core dependency
		{ "nvim-lua/plenary.nvim", lazy = false },
		{ "MunifTanjim/nui.nvim", lazy = false },

		-- UI / look & feel (craftzdog Solarized Osaka aesthetic)
		{ "craftzdog/solarized-osaka.nvim", lazy = false, priority = 1000 },
		{ "nvim-mini/mini.icons", version = false, lazy = false, priority = 900 },
		{ "folke/snacks.nvim", lazy = false, priority = 900 },
		{ "folke/noice.nvim", lazy = false },
		{ "folke/trouble.nvim", lazy = false },
		{ "nvim-lualine/lualine.nvim", lazy = false },
		{ "b0o/incline.nvim", lazy = false },
		{ "esmuellert/codediff.nvim", lazy = false },
		{ "folke/which-key.nvim", lazy = false },

		-- Editor & completion
		{ "stevearc/conform.nvim", lazy = false },
		{ "nvim-treesitter/nvim-treesitter", branch = "master", build = ":TSUpdate", lazy = false },
		{ "nvim-mini/mini.pairs", version = false, lazy = false },
		{ "nvim-mini/mini.diff", version = false, lazy = false },
		{
			"saghen/blink.cmp",
			version = "1.*",
			dependencies = { "rafamadriz/friendly-snippets" },
			lazy = false,
		},
		{ "folke/todo-comments.nvim", lazy = false },
		{ "lewis6991/gitsigns.nvim", lazy = false },
		{ "linrongbin16/gitlinker.nvim", lazy = false },
		{ "brenoprata10/nvim-highlight-colors", lazy = false },

		-- LSP & Mason
		{ "neovim/nvim-lspconfig", lazy = false },
		{ "mason-org/mason.nvim", lazy = false },
		{ "WhoIsSethDaniel/mason-tool-installer.nvim", lazy = false },

		-- Utilities & AI
		{ "stevearc/oil.nvim", lazy = false },
		{ "zbirenbaum/copilot.lua", cmd = "Copilot", event = "InsertEnter" },
	},
	install = { colorscheme = { "solarized-osaka" } },
	checker = { enabled = false },
	ui = { border = "rounded" },
})

require("plugins.ui")
require("plugins.treesitter")
require("plugins.editor")
require("plugins.lsp")
require("plugins.util")
require("plugins.keymaps")

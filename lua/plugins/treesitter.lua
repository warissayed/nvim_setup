-- Treesitter (nvim-treesitter master branch for Neovim 0.11.5)
if vim.fn.has("win32") == 1 then
	require("nvim-treesitter.install").compilers = { "zig", "gcc", "clang", "cl" }
end

require("nvim-treesitter.configs").setup({
	ensure_installed = {
		-- Core / Neovim
		"lua",
		"luadoc",
		"vim",
		"vimdoc",
		"query",
		"regex",
		"bash",
		-- Web / TS / JS / React / Angular
		"javascript",
		"typescript",
		"tsx",
		"jsdoc",
		"html",
		"css",
		"scss",
		"graphql",
		-- Systems & Backend
		"c",
		"cpp",
		"cmake",
		"python",
		"go",
		"gomod",
		"rust",
		"zig",
		"java",
		-- Data / Config / Docs
		"json",
		"jsonc",
		"yaml",
		"toml",
		"sql",
		"xml",
		"dockerfile",
		"gitignore",
		"diff",
		"http",
		"markdown",
		"markdown_inline",
	},
	auto_install = true,
	highlight = {
		enable = true,
		additional_vim_regex_highlighting = false,
	},
	indent = {
		enable = true,
	},
})

-- Render MDX with the Markdown parser
vim.treesitter.language.register("markdown", "mdx")

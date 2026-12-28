-- Mason + native Neovim 0.11 LSP configuration
-- Tailored to warissayed's repos & installed toolchains:
-- TS/JS/React/Next/Nest/Fastify/Angular/RN, HTML/CSS/Tailwind, C++, Python, Go, Rust, Zig, Java, Lua, Docker, JSON/YAML

require("mason").setup({
	ui = {
		border = "rounded",
	},
})

require("mason-tool-installer").setup({
	ensure_installed = {
		-- TS / JS / Web
		"vtsls",
		"eslint-lsp",
		"html-lsp",
		"css-lsp",
		"json-lsp",
		"tailwindcss-language-server",
		"prettierd",
		"prettier",
		-- C / C++ (CPP-DSA)
		"clangd",
		"clang-format",
		-- Python
		"pyright",
		"ruff",
		-- Go
		"gopls",
		"gofumpt",
		"goimports",
		-- Rust
		"rust-analyzer",
		-- Zig
		"zls",
		-- Java (JDK 21 installed locally)
		"jdtls",
		-- Lua (Neovim config)
		"lua-language-server",
		"stylua",
		"selene",
		-- DevOps / Config / Shell
		"yaml-language-server",
		"dockerfile-language-server",
		"shfmt",
		-- AI Copilot LSP
		"copilot-language-server",
	},
	auto_update = false,
	run_on_start = true,
	start_delay = 1500,
})

local capabilities = require("blink.cmp").get_lsp_capabilities({
	workspace = {
		fileOperations = {
			didRename = true,
			willRename = true,
		},
	},
})

vim.lsp.config("*", {
	capabilities = capabilities,
})

vim.lsp.enable({
	-- TS / JS / Web
	"vtsls",
	"eslint",
	"html",
	"cssls",
	"jsonls",
	"tailwindcss",
	-- Systems & Backend
	"clangd",
	"pyright",
	"gopls",
	"rust_analyzer",
	"zls",
	"jdtls",
	-- Config & DevOps
	"lua_ls",
	"yamlls",
	"dockerls",
})

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
	group = augroup,
	pattern = "*",
	command = "set nopaste",
})

-- Highlight the current line only in the active window
local cursorline_group = vim.api.nvim_create_augroup("CursorLine", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
	group = cursorline_group,
	pattern = "*",
	command = "setlocal cursorline",
})
vim.api.nvim_create_autocmd("WinLeave", {
	group = cursorline_group,
	pattern = "*",
	command = "setlocal nocursorline",
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- 4-space indent for Python, C++, Java, Go (go uses tabs by convention)
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "python", "cpp", "c", "java" },
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.expandtab = true
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "go" },
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.expandtab = false
	end,
})

-- Custom filetypes
vim.filetype.add({
	extension = {
		mjml = "html",
		mdx = "mdx",
	},
})

-- Auto-reload buffers when external agents (like Antigravity CLI / agy) edit files on disk
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose" }, {
	group = augroup,
	callback = function()
		if vim.fn.mode() ~= "c" and vim.bo.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
	group = augroup,
	callback = function(ev)
		local name = vim.fn.fnamemodify(ev.file, ":t")
		vim.notify("Reloaded " .. name .. " (changed on disk)", vim.log.levels.INFO)
	end,
})

-- Refresh custom tabline highlights if colorscheme changes
vim.api.nvim_create_autocmd("ColorScheme", {
	group = augroup,
	pattern = "*solarized-osaka*",
	callback = function()
		pcall(function()
			require("utils.tabline").setup()
		end)
	end,
})

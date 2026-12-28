---@class utils.antigravity
local M = {}

local editor = require("utils.editor")

--- Resolve the Antigravity CLI (`agy`) executable path across Windows, macOS, and Linux.
---@return string|nil
local function find_agy()
	if vim.fn.executable("agy") == 1 then
		return "agy"
	end

	local candidates = {}
	if vim.fn.has("win32") == 1 then
		local local_app = vim.env.LOCALAPPDATA
		if local_app then
			table.insert(candidates, local_app .. "\\agy\\bin\\agy.exe")
		end
	else
		local home = vim.env.HOME
		if home then
			table.insert(candidates, home .. "/.local/bin/agy")
		end
	end

	for _, path in ipairs(candidates) do
		if vim.fn.executable(path) == 1 then
			return path
		end
	end

	return nil
end

---@param position "right"|"float"
---@return snacks.terminal|nil
local function open_term(position)
	local bin = find_agy()
	if not bin then
		vim.notify(
			"Antigravity CLI (agy) not found.\n"
				.. "Install: irm https://antigravity.google/cli/install.ps1 | iex (Windows)\n"
				.. "     or: curl -fsSL https://antigravity.google/cli/install.sh | bash (macOS/Linux)",
			vim.log.levels.ERROR
		)
		return nil
	end

	local Snacks = require("snacks")
	local win_opts
	if position == "float" then
		win_opts = {
			position = "float",
			width = 0.88,
			height = 0.88,
			border = "rounded",
			title = " Antigravity CLI (agy) ",
			title_pos = "center",
		}
	else
		win_opts = {
			position = "right",
			width = 0.40,
			border = "rounded",
		}
	end

	return Snacks.terminal.toggle(bin, {
		cwd = vim.uv.cwd(),
		win = win_opts,
		env = {
			-- Helps terminal UIs pick rich colors
			COLORTERM = "truecolor",
		},
		interactive = true,
	})
end

--- Ensure the right-side agy split is open and return its terminal instance.
---@return snacks.terminal|nil
local function ensure_split()
	local bin = find_agy()
	if not bin then
		return open_term("right")
	end

	local Snacks = require("snacks")
	local term = Snacks.terminal.get(bin, {
		cwd = vim.uv.cwd(),
		create = true,
		win = {
			position = "right",
			width = 0.40,
			border = "rounded",
		},
		env = { COLORTERM = "truecolor" },
		interactive = true,
	})

	if term and not term:win_valid() then
		term:show()
	end
	return term
end

--- Send text to the running agy terminal (does NOT auto-press Enter unless submit=true).
---@param text string
---@param submit? boolean
local function send_to_agy(text, submit)
	local term = ensure_split()
	if not term or not term.buf or not vim.api.nvim_buf_is_valid(term.buf) then
		return
	end

	local job_id = vim.b[term.buf].terminal_job_id
	if not job_id or job_id <= 0 then
		vim.notify("agy terminal is still starting — try again in a second.", vim.log.levels.WARN)
		return
	end

	local payload = text .. (submit and "\r" or " ")
	vim.api.nvim_chan_send(job_id, payload)
	vim.cmd("startinsert")
end

--- Toggle agy in a persistent right-side split.
function M.toggle_split()
	open_term("right")
end

--- Toggle agy in a persistent floating window.
function M.toggle_float()
	open_term("float")
end

--- Send current file path and line number (e.g. src/app.ts#L42) to agy.
function M.send_file_ref()
	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath == "" then
		vim.notify("Buffer has no file path", vim.log.levels.WARN)
		return
	end
	local rel = vim.fn.fnamemodify(filepath, ":."):gsub("\\", "/")
	local ref = rel .. "#L" .. vim.fn.line(".")
	send_to_agy(ref, false)
end

--- Build a fenced Markdown codeblock for the last visual selection.
---@return string|nil
local function get_selection_codeblock()
	local start_line = vim.fn.line("'<")
	local end_line = vim.fn.line("'>")
	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
	if #lines == 0 then
		return nil
	end

	local filepath = vim.api.nvim_buf_get_name(0)
	local rel = filepath ~= "" and (vim.fn.fnamemodify(filepath, ":."):gsub("\\", "/")) or "buffer"
	local ft_to_lang = {
		typescriptreact = "tsx",
		javascriptreact = "jsx",
		typescript = "ts",
		javascript = "js",
	}
	local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype
	return "```" .. lang .. ' filename="' .. rel .. '" line=' .. start_line .. "\n" .. table.concat(lines, "\n") .. "\n```"
end

--- Send visual selection to agy as a Markdown codeblock (keeps cursor ready to type instruction).
function M.send_selection()
	local block = get_selection_codeblock()
	if not block then
		vim.notify("No text selected", vim.log.levels.WARN)
		return
	end
	send_to_agy(block .. "\n", false)
end

--- Prompt for an instruction and send it with the visual selection straight to agy.
function M.ask_selection()
	local block = get_selection_codeblock()
	if not block then
		vim.notify("No text selected", vim.log.levels.WARN)
		return
	end
	vim.ui.input({ prompt = "Ask Antigravity (agy): " }, function(prompt)
		if not prompt or prompt == "" then
			return
		end
		send_to_agy(prompt .. "\n\n" .. block, true)
	end)
end

-- Re-export helper so callers can use utils.antigravity or utils.editor cleanly
M.yank_file_ref = editor.yank_relative_path_with_line

return M

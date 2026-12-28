local M = {}

local origin_win = nil

--- Open Lazygit via snacks.nvim, remembering the launch window.
function M.open()
	origin_win = vim.api.nvim_get_current_win()
	Snacks.lazygit()
end

--- Refocus the window Lazygit was launched from.
function M.focus_origin()
	if origin_win and vim.api.nvim_win_is_valid(origin_win) then
		pcall(vim.api.nvim_set_current_win, origin_win)
	end
end

return M

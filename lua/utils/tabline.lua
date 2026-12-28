local M = {}

local SOLID_LEFT_ARROW = ""
local SOLID_RIGHT_ARROW = ""
local MAX_NAME_LENGTH = 20
local TRUNCATE_TO = 17

function M.setup()
	local ok, colors_mod = pcall(require, "solarized-osaka.colors")
	if not ok then
		return
	end
	local colors = colors_mod.setup()

	vim.api.nvim_set_hl(0, "TabLineActive", {
		fg = colors.base4,
		bg = colors.yellow,
		bold = true,
	})
	vim.api.nvim_set_hl(0, "TabLineInactive", {
		fg = colors.base0,
		bg = colors.base02,
	})
	vim.api.nvim_set_hl(0, "TabLineSepActive", {
		fg = colors.yellow,
		bg = "NONE",
	})
	vim.api.nvim_set_hl(0, "TabLineSepInactive", {
		fg = colors.base02,
		bg = "NONE",
	})
	vim.api.nvim_set_hl(0, "TabLineFill", {
		bg = "NONE",
	})
end

local function get_icon(filename)
	local ok, mini_icons = pcall(require, "mini.icons")
	if ok and mini_icons.get then
		return mini_icons.get("file", filename)
	end
	return "", "Normal"
end

local function get_buf_info(bufnr)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local buftype = vim.bo[bufnr].buftype
	local filetype = vim.bo[bufnr].filetype

	if buftype == "terminal" then
		return "[Terminal]", ""
	end

	if filetype == "oil" then
		local dir = bufname:gsub("^oil://", "")
		dir = vim.fn.fnamemodify(dir, ":~")
		if #dir > MAX_NAME_LENGTH then
			dir = "…" .. dir:sub(-TRUNCATE_TO)
		end
		return dir, "󰉋"
	end

	if bufname == "" then
		return "[No Name]", ""
	end

	local filename = vim.fn.fnamemodify(bufname, ":t")
	local icon = get_icon(filename)

	if #filename > MAX_NAME_LENGTH then
		filename = filename:sub(1, TRUNCATE_TO) .. "…"
	end

	return filename, icon
end

local function render_tab(tabnr, is_active)
	local buflist = vim.fn.tabpagebuflist(tabnr)
	local winnr = vim.fn.tabpagewinnr(tabnr)
	local bufnr = buflist[winnr]
	if not bufnr then
		return ""
	end

	local filename, icon = get_buf_info(bufnr)
	local modified = vim.bo[bufnr].modified

	local title = "   " .. (icon ~= "" and (icon .. " ") or "") .. filename
	if modified then
		title = "   [+] " .. (icon ~= "" and (icon .. " ") or "") .. filename
	end
	title = title .. "   "

	local tab_hl = is_active and "%#TabLineActive#" or "%#TabLineInactive#"
	local sep_hl = is_active and "%#TabLineSepActive#" or "%#TabLineSepInactive#"

	return string.format(
		"%%%dT%s%s%s%s%s%s%%T",
		tabnr,
		sep_hl,
		SOLID_LEFT_ARROW,
		tab_hl,
		title,
		sep_hl,
		SOLID_RIGHT_ARROW
	)
end

function M.render()
	local ok, result = pcall(function()
		local parts = {}
		local current_tab = vim.fn.tabpagenr()
		local tab_count = vim.fn.tabpagenr("$")

		for tabnr = 1, tab_count do
			parts[#parts + 1] = render_tab(tabnr, tabnr == current_tab)
		end

		return table.concat(parts) .. "%#TabLineFill#"
	end)

	if not ok then
		return "%#TabLineFill#"
	end
	return result
end

return M

---@class utils.lualine
local M = {}

local root_patterns = {
	".git",
	"package.json",
	"Cargo.toml",
	"go.mod",
	"pyproject.toml",
	"CMakeLists.txt",
	"pom.xml",
	"build.gradle",
	"build.zig",
	"Makefile",
	"lua",
}

local function get_cwd()
	return vim.uv.cwd() or vim.fn.getcwd()
end

local function normalize(path)
	if path:sub(1, 1) == "~" then
		path = vim.fn.expand(path)
	end
	path = vim.uv.fs_realpath(path) or path
	return (path:gsub("\\", "/"):gsub("/$", ""))
end

local function get_root()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		path = get_cwd()
	end
	path = vim.fs.dirname(path)

	local root = vim.fs.find(root_patterns, { path = path, upward = true })[1]
	if root then
		return normalize(vim.fs.dirname(root))
	end

	return normalize(get_cwd())
end

local function starts_with_path(path, prefix)
	if vim.fn.has("win32") == 1 then
		return path:lower():find(prefix:lower(), 1, true) == 1
	end
	return path:find(prefix, 1, true) == 1
end

---@param opts? {relative?: "cwd"|"root", modified_hl?: string, directory_hl?: string, filename_hl?: string, modified_sign?: string, readonly_icon?: string, length?: number}
function M.pretty_path(opts)
	opts = vim.tbl_extend("force", {
		relative = "cwd",
		modified_hl = "MatchParen",
		directory_hl = "",
		filename_hl = "Bold",
		modified_sign = "",
		readonly_icon = " 󰌾 ",
		length = 3,
	}, opts or {})

	return function(self)
		local path = vim.fn.expand("%:p")
		if path == "" then
			return ""
		end

		path = normalize(path)
		local cwd = normalize(get_cwd())
		local root = opts.relative == "root" and get_root() or cwd

		if starts_with_path(path, root) then
			path = path:sub(#root + 2)
		end

		local sep = "/"
		local parts = vim.split(path, "[\\/]")

		if opts.length > 0 and #parts > opts.length then
			local truncated = { parts[1], "…" }
			for i = #parts - opts.length + 2, #parts do
				table.insert(truncated, parts[i])
			end
			parts = truncated
		end

		local filename = parts[#parts]
		local dir = ""
		if #parts > 1 then
			dir = table.concat(vim.list_slice(parts, 1, #parts - 1), sep) .. sep
		end

		local hl_group = "lualine_c_normal"
		if self and self.options and self.options.section then
			hl_group = "lualine_" .. self.options.section .. "_normal"
		end

		local dir_hl = opts.directory_hl ~= "" and opts.directory_hl or nil
		local dir_part = dir_hl and ("%#" .. dir_hl .. "#" .. dir .. "%#" .. hl_group .. "#") or dir

		local modified = vim.bo.modified
		local readonly = vim.bo.readonly or not vim.bo.modifiable

		local file_hl = modified and opts.modified_hl or opts.filename_hl
		local file_part = file_hl and file_hl ~= "" and ("%#" .. file_hl .. "#" .. filename .. "%#" .. hl_group .. "#")
			or filename

		local result = dir_part .. file_part
		if modified and opts.modified_sign ~= "" then
			result = result .. opts.modified_sign
		end
		if readonly then
			result = result .. opts.readonly_icon
		end
		return result
	end
end

function M.root_dir(opts)
	opts = vim.tbl_extend("force", {
		cwd = false,
		subdirectory = true,
		parent = true,
		other = true,
		icon = "󱉭 ",
		color = function()
			return { fg = Snacks and Snacks.util.color("Special") or nil }
		end,
	}, opts or {})

	local function get()
		local cwd = normalize(get_cwd())
		local root = get_root()
		local name = vim.fs.basename(root)

		local same = vim.fn.has("win32") == 1 and root:lower() == cwd:lower() or root == cwd
		if same then
			return opts.cwd and name
		elseif starts_with_path(root, cwd) then
			return opts.subdirectory and name
		elseif starts_with_path(cwd, root) then
			return opts.parent and name
		else
			return opts.other and name
		end
	end

	return {
		function()
			return (opts.icon and opts.icon .. " ") .. get()
		end,
		cond = function()
			return type(get()) == "string"
		end,
		color = opts.color,
	}
end

function M.macro_recording(opts)
	opts = vim.tbl_extend("force", {
		icon = "󰑋 ",
		color = function()
			return { fg = Snacks and Snacks.util.color("DiagnosticError") or "#db302d", gui = "bold" }
		end,
	}, opts or {})

	return {
		function()
			return opts.icon .. vim.fn.reg_recording()
		end,
		cond = function()
			return vim.fn.reg_recording() ~= ""
		end,
		color = opts.color,
	}
end

return M

local keymap = vim.keymap

local function map(entries)
	for _, entry in ipairs(entries) do
		keymap.set(entry.mode or "n", entry[1], entry[2], {
			desc = entry.desc,
			silent = entry.silent ~= false,
			noremap = entry.noremap ~= false,
			expr = entry.expr,
			nowait = entry.nowait,
			buffer = entry.buffer,
		})
	end
end

-- File Tree (VS Code-style sidebar via snacks.explorer) + Oil floating editor
local Snacks = require("snacks")
map({
	{
		"<leader>e",
		function()
			Snacks.explorer()
		end,
		desc = "Toggle File Tree Sidebar",
	},
	{
		"<C-b>",
		function()
			Snacks.explorer()
		end,
		desc = "Toggle File Tree Sidebar (VS Code key)",
	},
	{
		"sf",
		function()
			require("oil").open_float(nil, { preview = {} })
		end,
		desc = "Open floating file explorer (oil)",
	},
})

-- LSP (Snacks-powered pickers)
map({
	{
		"gd",
		function()
			Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
		end,
		desc = "LSP Goto Definition",
	},
	{ "gD", Snacks.picker.lsp_declarations, desc = "LSP Goto Declaration" },
	{ "gy", Snacks.picker.lsp_type_definitions, desc = "LSP Goto Type Definition" },
	{ "gr", Snacks.picker.lsp_references, desc = "LSP References" },
	{
		"gI",
		function()
			local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
			if #clients > 0 then
				local params = vim.lsp.util.make_position_params(0, "utf-16")
				clients[1]:request("workspace/executeCommand", {
					command = "typescript.goToSourceDefinition",
					arguments = { params.textDocument.uri, params.position },
				}, function(err, result)
					if err then
						vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
						return
					end
					if result and #result > 0 then
						vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
					else
						vim.notify("No source definition found", vim.log.levels.INFO)
					end
				end, 0)
			else
				vim.lsp.buf.implementation()
			end
		end,
		desc = "Goto Source Definition / Implementation",
	},
	{ "K", vim.lsp.buf.hover, desc = "Hover Docs" },
	{ "gK", vim.lsp.buf.signature_help, desc = "Signature Help" },
	{ "<C-k>", vim.lsp.buf.signature_help, desc = "Signature Help", mode = "i" },
	{
		"<C-j>",
		function()
			vim.diagnostic.jump({ count = 1, float = true })
		end,
		desc = "Next Diagnostic",
	},
	{
		"[d",
		function()
			vim.diagnostic.jump({ count = -1, float = true })
		end,
		desc = "Prev Diagnostic",
	},
	{
		"]d",
		function()
			vim.diagnostic.jump({ count = 1, float = true })
		end,
		desc = "Next Diagnostic",
	},
	{ "<leader>ca", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "x" } },
	{ "<leader>cr", vim.lsp.buf.rename, desc = "Rename Symbol" },
	{
		"<leader>f",
		function()
			require("conform").format({ async = true, lsp_format = "fallback" })
		end,
		desc = "Format Code",
		mode = { "n", "x" },
	},
})

-- Snacks pickers & Lazygit (craftzdog style)
map({
	{ "<leader>cl", Snacks.picker.lsp_config, desc = "LSP Info" },
	{ "<leader>cR", Snacks.rename.rename_file, desc = "Rename File" },
	{ ";f", Snacks.picker.files, desc = "Find Files" },
	{ ";r", Snacks.picker.grep, desc = "Live Grep" },
	{ ";;", Snacks.picker.resume, desc = "Resume Last Picker" },
	{ ";e", Snacks.picker.diagnostics, desc = "Diagnostics Picker" },
	{ ";c", Snacks.picker.lsp_incoming_calls, desc = "LSP Incoming Calls" },
	{ ";n", Snacks.picker.notifications, desc = "Notifications History" },
	{
		";t",
		function()
			Snacks.picker.todo_comments()
		end,
		desc = "Search TODOs",
	},
	{
		"\\\\",
		function()
			Snacks.picker.buffers({
				confirm = function(picker, item)
					picker:close()
					if not item then
						return
					end
					vim.schedule(function()
						for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
							for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
								if vim.api.nvim_win_get_buf(win) == item.buf then
									vim.api.nvim_set_current_tabpage(tab)
									vim.api.nvim_set_current_win(win)
									return
								end
							end
						end
						vim.api.nvim_set_current_buf(item.buf)
					end)
				end,
			})
		end,
		desc = "List Open Buffers",
	},
	{
		";g",
		function()
			require("utils.lazygit").open()
		end,
		desc = "Open Lazygit",
	},
	{ ";h", Snacks.picker.git_diff, desc = "Git Diff (Hunks)" },
	{
		"]]",
		function()
			Snacks.words.jump(vim.v.count1)
		end,
		desc = "Next Word Reference",
		mode = { "n", "t" },
	},
	{
		"[[",
		function()
			Snacks.words.jump(-vim.v.count1)
		end,
		desc = "Prev Word Reference",
		mode = { "n", "t" },
	},
})

-- Trouble diagnostics panel
map({
	{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
	{ "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
	{ "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
	{ "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
})

-- Git (gitsigns, mini.diff, codediff, gitlinker)
map({
	{
		"<leader>gb",
		function()
			require("gitsigns").blame_line()
		end,
		desc = "Blame Current Line",
	},
	{
		"<leader>gB",
		function()
			require("gitsigns").blame()
		end,
		desc = "Blame Buffer",
	},
	{
		"<leader>gs",
		function()
			local gs = require("gitsigns")
			if #(gs.get_hunks() or {}) > 0 then
				gs.stage_buffer()
			else
				gs.reset_buffer_index()
			end
		end,
		desc = "Toggle Stage Buffer",
	},
	{
		"<leader>gh",
		function()
			require("gitsigns").stage_hunk()
		end,
		desc = "Toggle Stage Hunk",
	},
	{
		"<leader>gp",
		function()
			require("gitsigns").preview_hunk()
		end,
		desc = "Preview Hunk",
	},
	{
		"<leader>gd",
		function()
			require("mini.diff").toggle_overlay()
		end,
		desc = "Toggle MiniDiff Overlay",
	},
	{ "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Toggle CodeDiff" },
	{ "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "File History (Current)" },
	{ "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "File History (Repo)" },
})

-- Antigravity CLI (agy) agentic coding integration
map({
	{
		"<leader>aa",
		function()
			require("utils.antigravity").toggle_split()
		end,
		desc = "Toggle Antigravity CLI (right split)",
	},
	{
		"<leader>af",
		function()
			require("utils.antigravity").toggle_float()
		end,
		desc = "Toggle Antigravity CLI (float)",
	},
	{
		"<leader>ap",
		function()
			require("utils.antigravity").send_file_ref()
		end,
		desc = "Send file:line ref to agy",
	},
	{
		"<leader>as",
		":<C-u>lua require('utils.antigravity').send_selection()<CR>",
		desc = "Send selection codeblock to agy",
		mode = "v",
	},
	{
		"<leader>aq",
		":<C-u>lua require('utils.antigravity').ask_selection()<CR>",
		desc = "Ask agy about selection",
		mode = "v",
	},
	{
		"<leader>ar",
		"<cmd>checktime<CR>",
		desc = "Reload files edited on disk",
	},
})

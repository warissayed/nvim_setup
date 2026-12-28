if vim.loader then
	vim.loader.enable()
end

_G.UserIcons = require("utils.icons")

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.commands")
require("plugins")

-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

-- Workaround for neo-tree + nui.nvim: NuiTree.Node stores `_tree` (which contains
-- functions), causing `vim.json.encode` in `neo-tree.clipboard.sync.universal`
-- to fail with "Cannot serialise function: type not supported".
local function sanitize_for_json(val, seen)
	local t = type(val)
	if t == "string" or t == "number" or t == "boolean" then
		return val
	elseif t ~= "table" then
		return nil
	end
	seen = seen or {}
	if seen[val] then
		return nil
	end
	seen[val] = true
	local out = {}
	for k, v in pairs(val) do
		if k ~= "_tree" and (type(k) == "string" or type(k) == "number") then
			local sv = sanitize_for_json(v, seen)
			if sv ~= nil then
				out[k] = sv
			end
		end
	end
	seen[val] = nil
	return out
end

local universal_clipboard_sync = {
	new = function(_, sync_opts)
		local UniversalBackend = require("neo-tree.clipboard.sync.universal")
		local backend = UniversalBackend:new(sync_opts)
		if not backend then
			return nil
		end
		local orig_save = backend.save
		backend.save = function(self, state)
			local clean_state = setmetatable({
				clipboard = sanitize_for_json(state.clipboard) or {},
			}, { __index = state })
			return orig_save(self, clean_state)
		end
		return backend
	end,
}

return {
	"nvim-neo-tree/neo-tree.nvim",
	version = "*",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
		"MunifTanjim/nui.nvim",
	},
	cmd = "Neotree",
	keys = {
		{ "\\", ":Neotree toggle right<CR>", desc = "Toggle right explorer", silent = true },
		{ "<leader>e", ":Neotree reveal right<CR>", desc = "Reveal file in explorer", silent = true },
		{ "<leader>gs", ":Neotree toggle git_status left<CR>", desc = "[G]it [S]tatus panel", silent = true },
	},
	opts = {
		enable_git_status = true,
		clipboard = {
			sync = universal_clipboard_sync,
		},
		window = {
			position = "right",
		},
		filesystem = {
			use_libuv_file_watcher = true,
			filtered_items = {
				visible = true,
				hide_dotfiles = false,
				hide_gitignored = false,
			},
			window = {
				mappings = {
					["\\"] = "close_window",
					["n"] = "add",
					["N"] = "add_directory",
					["r"] = "rename",
					["x"] = "cut_to_clipboard",
					["y"] = "copy_to_clipboard",
					["p"] = "paste_from_clipboard",
					["d"] = "delete",
				},
			},
		},
	},
}

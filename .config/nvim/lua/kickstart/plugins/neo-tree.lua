-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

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

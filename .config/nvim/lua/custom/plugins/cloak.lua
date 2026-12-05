return {
	{
		"laytan/cloak.nvim",
		event = { "BufReadPre", "BufNewFile" },
		keys = {
			{ "<leader>te", "<cmd>CloakToggle<cr>", desc = "[T]oggle [E]nv redact (Cloak)" },
			{ "<leader>tp", "<cmd>CloakPreviewLine<cr>", desc = "[T]oggle [P]review env line" },
		},
		opts = {
			enabled = true,
			cloak_character = "*",
			highlight_group = "Comment",
			cloak_length = nil,
			try_all_patterns = true,
			patterns = {
				{
					file_pattern = { ".env", ".env.[^e]*", ".env.e[^x]*", "*.env" },
					cloak_pattern = "=.+",
					replace = nil,
				},
			},
		},
	},
}

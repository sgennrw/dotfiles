-- Image + Markdown preview
return {
	-- Inline images (png/jpg/gif/svg/pdf...) via kitty graphics protocol.
	-- Needs a supporting terminal (Ghostty, Kitty, WezTerm). Optional: brew install imagemagick
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			image = { enabled = true },
		},
		config = function(_, opts)
			require("snacks").setup(opts)
			local Image = Snacks.image.image
			local terminal = Snacks.image.terminal
			Image.del = function(self, pid)
				for _, p in ipairs(pid and { pid } or vim.tbl_keys(self.placements)) do
					if self.placements[p] then
						terminal.request({ a = "d", d = "i", i = self.id, p = p })
						self.placements[p] = nil
					end
				end
				if not next(self.placements) then
					terminal.request({ a = "d", d = "i", i = self.id })
					self.sent = false
				end
			end

			local Placement = Snacks.image.placement
			local orig_update = Placement.update
			Placement.update = function(self)
				if self.hidden and self:ready() and #self:wins() > 0 then
					self.hidden = false
				end
				return orig_update(self)
			end

			vim.api.nvim_create_autocmd("BufReadCmd", {
				pattern = "*.PNG,*.JPG,*.JPEG,*.GIF,*.BMP,*.WEBP,*.TIFF,*.HEIC,*.AVIF",
				group = vim.api.nvim_create_augroup("snacks.image.uppercase", { clear = true }),
				callback = function(e)
					Snacks.image.buf.attach(e.buf)
				end,
			})
		end,
		keys = {
			{
				"<leader>pi",
				function()
					local buf_name = vim.api.nvim_buf_get_name(0)
					if buf_name ~= "" and buf_name:lower():match("%.svg$") and vim.fn.filereadable(buf_name) == 1 then
						local function open_svg_float(img_path, cleanup_dir)
							local win = Snacks.win({
								width = math.max(20, math.floor(vim.o.columns * 0.7)),
								height = math.max(10, math.floor(vim.o.lines * 0.7)),
								border = "rounded",
								title = " " .. vim.fn.fnamemodify(buf_name, ":t") .. " ",
								title_pos = "center",
								enter = true,
								wo = { winblend = Snacks.image.terminal.env().placeholders and 0 or nil },
								bo = { filetype = "image", modifiable = false, swapfile = false },
								keys = { q = "close", ["<Esc>"] = "close" },
								on_close = cleanup_dir and function()
									vim.fn.delete(cleanup_dir, "rf")
								end or nil,
							})
							Snacks.image.terminal.detect(function()
								if win:valid() then
									Snacks.image.placement.new(win.buf, img_path, { conceal = true, auto_resize = true })
								end
							end)
						end

						if vim.fn.executable("qlmanage") == 1 then
							local tmp_dir = vim.fn.tempname()
							vim.fn.mkdir(tmp_dir, "p")
							vim.system({ "qlmanage", "-t", "-s", "1024", "-o", tmp_dir, buf_name }, {}, function(res)
								vim.schedule(function()
									local png_path = tmp_dir .. "/" .. vim.fn.fnamemodify(buf_name, ":t") .. ".png"
									if res.code ~= 0 or vim.fn.filereadable(png_path) ~= 1 then
										vim.fn.delete(tmp_dir, "rf")
										vim.notify("Failed to render SVG preview", vim.log.levels.ERROR)
										return
									end
									open_svg_float(png_path, tmp_dir)
								end)
							end)
						else
							open_svg_float(buf_name, nil)
						end
						return
					end
					Snacks.image.hover()
				end,
				desc = "[P]review [I]mage under cursor",
			},
		},
	},
	-- Live in-buffer markdown rendering
	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		ft = { "markdown" },
		opts = {},
		keys = {
			{ "<leader>pm", "<cmd>RenderMarkdown toggle<cr>", desc = "[P]review [M]arkdown (in-buffer toggle)" },
		},
	},
	-- Rendered preview in the browser, live-synced
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		ft = { "markdown" },
		build = "cd app && npm install",
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
		end,
		keys = {
			{ "<leader>pb", "<cmd>MarkdownPreviewToggle<cr>", desc = "[P]review markdown in [B]rowser" },
		},
	},
}

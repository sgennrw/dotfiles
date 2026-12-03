return {
  { -- Add indentation guides even on blank lines (requires Neovim 0.9+)
    'lukas-reineke/indent-blankline.nvim',
    -- Enable `lukas-reineke/indent-blankline.nvim`
    -- See `:help ibl`
    main = 'ibl',
    cond = function()
      return vim.fn.has 'nvim-0.9' == 1
    end,
    opts = {},
  },
}

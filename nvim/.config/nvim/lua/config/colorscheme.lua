vim.cmd.colorscheme("catppuccin")

-- Keep the text color of the colorscheme, remove only the background.
local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
vim.api.nvim_set_hl(0, "Normal", { fg = normal.fg, bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

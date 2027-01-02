local add = "#005f00"
local delete = "#5f0000"
local change = "#1d3f6b"
local line_nr = "#9399b2"

return {
  "CoreyKaylor/diffbandit.nvim",
  cmd = { "DiffBandit", "DiffBanditLaunch" },
  init = function()
    -- Show the raw text in diffs: init.lua sets conceallevel = 1, which hides Markdown markers.
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("diffbandit_conceal", { clear = true }),
      pattern = { "DiffBanditSessionOpen", "DiffBanditFileChanged" },
      callback = function(args)
        local tab = args.data.tabpage
        -- The event fires before the UI is complete.
        vim.schedule(function()
          if not (tab and vim.api.nvim_tabpage_is_valid(tab)) then
            return
          end
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            vim.api.nvim_set_option_value("conceallevel", 0, { scope = "local", win = win })
          end
        end)
      end,
    })
  end,
  opts = {
    ui = {
      theme = {
        -- Terminal background: Normal has no background in config/colorscheme.lua.
        background = "#07303d",
        colors = {
          add = add,
          delete = delete,
          change = change,
          change_emphasis = "#2f5f9e",
        },
        highlights = {
          DiffBanditLineNumberLeft = { fg = line_nr },
          DiffBanditLineNumberRight = { fg = line_nr },
          DiffBanditLineNumberLeftDelete = { fg = line_nr, bg = delete },
          DiffBanditLineNumberLeftChange = { fg = line_nr, bg = change },
          DiffBanditLineNumberRightAdd = { fg = line_nr, bg = add },
          DiffBanditLineNumberRightChange = { fg = line_nr, bg = change },
        },
      },
    },
  },
}

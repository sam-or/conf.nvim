vim.opt_local.spell = true
vim.opt_local.spelllang = 'en_au'

-- vim.opt_local.colorcolumn = '50,72'
vim.opt_local.textwidth = 72

-- Highlight commit message violations in red
vim.api.nvim_set_hl(0, 'GitCommitError', {
  fg = '#ff0000',
})

local patterns = {
  -- Subject: highlight characters exceeding 50 columns
  [[\%1l\%>50v.]],

  -- Separator: the second line must be empty
  [[\%2l.]],

  -- Body: highlight characters exceeding 72 columns
  -- Ignore Git-generated comment lines starting with #
  [[\%>2l^[^#].\{-}\zs\%>72v.*]],
}

-- Apply highlighting dynamically as the commit message is edited
for _, pattern in ipairs(patterns) do
  vim.fn.matchadd('GitCommitError', pattern, 10)
end

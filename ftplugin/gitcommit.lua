vim.opt_local.spell = true
vim.opt_local.spelllang = 'en_au'

-- vim.opt_local.colorcolumn = '50,72'
vim.opt_local.textwidth = 72

-- Disable column highlighting
vim.opt_local.colorcolumn = ''

-- Highlight commit message violations in red
vim.api.nvim_set_hl(0, 'GitCommitError', {
  fg = '#ff0000',
})

local buf = vim.api.nvim_get_current_buf()
local ns = vim.api.nvim_create_namespace 'gitcommit_validation'

local function validate()
  -- Clear previous validation highlights
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  for i, line in ipairs(lines) do
    -- Stop at Git's scissors marker, ignoring the entire diff
    if line:match '^# %-+ >8 %-+$' then break end

    -- Ignore Git-generated comments
    if not line:match '^#' then
      -- Subject: maximum 50 characters
      -- Separator: must be empty
      -- Body: maximum 72 characters
      local limit = i == 1 and 50 or i == 2 and 0 or 72

      if vim.fn.strchars(line) > limit then
        local col = vim.fn.byteidxcomp(line, limit)

        -- Highlight only the characters exceeding the limit
        vim.api.nvim_buf_set_extmark(buf, ns, i - 1, col, {
          end_col = #line,
          hl_group = 'GitCommitError',
          priority = 200,
        })
      end
    end
  end
end

-- Revalidate automatically when editing the commit message
vim.api.nvim_create_autocmd({
  'TextChanged',
  'TextChangedI',
  'TextChangedP',
}, {
  buffer = buf,
  callback = validate,
})

-- Validate the initial commit message
validate()

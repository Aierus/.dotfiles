local M = {}
local api = vim.api
local group = api.nvim_create_augroup('WorkRustStatus', { clear = true })

-- Take declarations from the hover header, never examples from the documentation.
local function declaration(contents)
  local header = (contents.value or ''):match('^(.-)\n%-%-%-') or contents.value or ''
  for block in header:gmatch('```rust\n(.-)\n```') do
    local line = vim.trim(block:gsub('%s+', ' ')):gsub('^let ', '')
    if line:match('^[%w_]+: ') or line:match('^mut [%w_]+: ') or line:match('^fn ') then
      return line
    end
  end
end

function M.attach(client, buf)
  vim.lsp.inlay_hint.enable(false, { bufnr = buf })
  api.nvim_clear_autocmds({ group = group, buffer = buf, event = {
    'CursorHold', 'CursorMoved', 'InsertEnter', 'BufLeave', 'WinLeave', 'TextChanged',
  } })
  local pending
  local function clear()
    if pending then client:cancel_request(pending) end
    pending = nil
    if vim.w.rust_type then
      vim.w.rust_type = nil
      vim.cmd.redrawstatus()
    end
  end
  api.nvim_create_autocmd({ 'CursorMoved', 'InsertEnter', 'BufLeave', 'WinLeave', 'TextChanged' },
    { group = group, buffer = buf, callback = clear })
  api.nvim_create_autocmd('CursorHold', {
    group = group, buffer = buf,
    callback = function()
      local win = api.nvim_get_current_win()
      local width = api.nvim_win_get_width(win)
      width = math.min(60, width - (width < 125 and 36 or 95))
      if width < 14 or vim.fn.expand('<cword>') == '' then return end
      local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
      local _, id = client:request('textDocument/hover', params, function(err, result, ctx)
        if pending ~= ctx.request_id then return end
        pending = nil
        if err or not result or not result.contents or win ~= api.nvim_get_current_win()
          or buf ~= api.nvim_get_current_buf() then return end
        local text = declaration(result.contents)
        if not text then return end
        if vim.fn.strdisplaywidth(text) > width then
          text = vim.fn.strcharpart(text, 0, width - 1) .. '…'
        end
        vim.w.rust_type = '  ' .. text
        vim.cmd.redrawstatus()
      end, buf)
      pending = id
    end,
  })
end

return M

local tools = require('work.tools')
if not tools.available('conform.nvim') then return end
local conform = require('conform')
local web = { 'typescript', 'typescriptreact', 'javascript', 'javascriptreact', 'json', 'jsonc',
              'html', 'css', 'scss', 'markdown', 'yaml' }
local formatters = { rust = { 'rustfmt' } }
for _, ft in ipairs(web) do formatters[ft] = { 'prettier' } end

-- Prettier resolves project config (including package.json) and .editorconfig.
-- Leave unconfigured projects alone on save. Explicit formatting is always available.
local function on_save(buf)
  local ft = vim.bo[buf].filetype
  if vim.b[buf].disable_autoformat or not formatters[ft] then return end
  if ft ~= 'rust' then
    local path = vim.api.nvim_buf_get_name(buf)
    if path == '' then return end
    local binary = conform.get_formatter_info('prettier', buf)
    if not binary.available then return end
    local result = vim.system({ binary.command, '--find-config-path', path },
      { cwd = vim.fs.dirname(path), text = true }):wait(1500)
    if result.code ~= 0 then return end
  end
  return { timeout_ms = 2500, lsp_format = 'never' }
end

conform.setup({ formatters_by_ft = formatters, format_on_save = on_save })
tools.bind('fm', function()
  conform.format({ timeout_ms = 3000, lsp_format = 'fallback' })
end, 'Format buffer')
tools.bind('ft', function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify('Format on save: ' .. (vim.b.disable_autoformat and 'off' or 'on'))
end, 'Toggle buffer autoformat')

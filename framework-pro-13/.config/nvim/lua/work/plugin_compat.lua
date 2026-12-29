-- Remove each adapter once its plugin uses the current Neovim API.
-- Give only the affected module a local vim table, preserving the global API.
if vim.fn.has('nvim-0.13') == 0 then return end

local function overlay(base, overrides)
  return setmetatable(overrides, { __index = base })
end

local function adapt(name, overrides)
  local module = vim.loader.find(name)[1]
  if not module or package.loaded[name] or package.preload[name] then return end
  package.preload[name] = function(...)
    local chunk = assert(loadfile(module.modpath))
    setfenv(chunk, overlay(_G, { vim = overlay(vim, overrides()) }))
    return chunk(...)
  end
end

adapt('plenary.log', function()
  return { F = overlay(vim.F, { if_nil = vim.nonnil }) }
end)

adapt('cmp_luasnip', function()
  local function validate(name, ...)
    if type(name) ~= 'table' then return vim.validate(name, ...) end
    for option, spec in pairs(name) do
      vim.validate(option, unpack(spec, 1, 3))
    end
  end
  return { validate = validate }
end)

adapt('cmp.view.docs_view', function()
  local function render(buf, lines)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    if vim.treesitter.language.add('markdown') then
      vim.treesitter.start(buf, 'markdown')
    end
  end
  local util = overlay(vim.lsp.util, { stylize_markdown = render })
  return { lsp = overlay(vim.lsp, { util = util }) }
end)

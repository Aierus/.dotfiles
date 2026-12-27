local capabilities = vim.lsp.protocol.make_client_capabilities()
if pcall(require,'cmp') and pcall(require,'luasnip') and pcall(require,'lspkind') and pcall(require,'cmp_nvim_lsp') then
local cmp = require("cmp")
local util = vim.fs
local luasnip = require("luasnip")
local lspkind = require("lspkind")
capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Load snippets from honza/vim-snippets (SnipMate format, includes Rust)
require("luasnip.loaders.from_snipmate").lazy_load()
-- Load snippets from VSCode-format plugins (e.g. vim-react-snippets)
require("luasnip.loaders.from_vscode").lazy_load()

vim.o.updatetime = 1000

-- =========================
-- nvim-cmp (completion)
-- =========================

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },

  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.confirm({ select = true })
      else
        fallback()
      end
    end, { "i", "s" }),

    ["<Up>"] = cmp.mapping.select_prev_item(),
    ["<Down>"] = cmp.mapping.select_next_item(),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
  }),

--   window = {
--     completion = cmp.config.window.bordered({
--       max_height = 10,
--     }),
--     documentation = cmp.config.window.bordered(),
--   },

	window = {
		completion = {
			border = "rounded",
			winhighlight = "Normal:Pmenu,FloatBorder:PmenuBorder,CursorLine:PmenuSel,Search:None", 
			side_padding = 0,
			max_height = 10
		},

		documentation = {
			border = "rounded",
			winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
		},
	},

  sources = {
    { name = "nvim_lsp" },
    { name = "luasnip" },
  },

  formatting = {
    format = lspkind.cmp_format({
      mode = "symbol_text",
      maxwidth = 50,
    }),
  },
})

end

require('work.languages').setup(capabilities)

-- =========================
-- Diagnostics
-- =========================

vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "always",
  },
})

vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})

vim.keymap.set("n", "K", vim.lsp.buf.hover, {
  desc = "Show hover documentation",
})

vim.keymap.set('n','gd',function()
  vim.lsp.buf.definition({on_list=function(list)
    if #list.items == 0 then vim.lsp.buf.declaration() else
      vim.fn.setqflist({}, ' ', list)
      vim.cmd('cfirst')
    end
  end})
end)

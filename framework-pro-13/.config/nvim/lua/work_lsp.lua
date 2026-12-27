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

-- =========================
-- LSP: rust-analyzer
-- =========================

end
vim.lsp.config("rust_analyzer", {
  cmd = {"rust-analyzer"}, filetypes = {"rust"},
  capabilities = capabilities,

	root_markers={ "Cargo.toml" },

  on_attach = function(_, bufnr)
    if vim.lsp.inlay_hint then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end
  end,

  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      checkOnSave = true,
      check = { command = "clippy" },

      inlayHints = {
        bindingModeHints = { enable = true },
        chainingHints = { enable = true },
        closingBraceHints = { enable = true },
        closureReturnTypeHints = { enable = "always" },
        lifetimeElisionHints = {
          enable = "always",
          useParameterNames = true,
        },
        parameterHints = { enable = true },
        typeHints = { enable = true },
      },
    },
  },
})

if vim.fn.executable("rust-analyzer") == 1 then vim.lsp.enable("rust_analyzer") end

-- =========================
-- LSP: ts_ls
-- =========================

vim.lsp.config("ts_ls", {
  filetypes = {"typescript","typescriptreact","javascript","javascriptreact"},
  capabilities = capabilities,

	cmd = { "typescript-language-server", "--stdio" },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json" },

  -- on_attach = function(client, bufnr)
  --   client.server_capabilities.documentFormattingProvider = false
  --   client.server_capabilities.documentRangeFormattingProvider = false

  --   if vim.lsp.inlay_hint then
  --     vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  --   end
  -- end,

	init_options = {
    hostInfo = "neovim",
    preferences = {
      includeCompletionsForModuleExports = true,
      includeCompletionsForImportStatements = true,
    },
  },

  settings = {
    -- 🔑 This is the important part
    tsserver = {
      useWorkspaceDependencies = true,
      -- Empty string = auto-detect nearest node_modules/typescript
      path = "",
    },

    typescript = {
      inlayHints = {
        includeInlayParameterNameHints = "all",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = true,
        includeInlayFunctionLikeReturnTypeHints = true,
        includeInlayEnumMemberValueHints = true,
      },
    },

    javascript = {
      inlayHints = {
        includeInlayParameterNameHints = "all",
        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        includeInlayFunctionParameterTypeHints = true,
        includeInlayVariableTypeHints = true,
        includeInlayPropertyDeclarationTypeHints = true,
        includeInlayFunctionLikeReturnTypeHints = true,
        includeInlayEnumMemberValueHints = true,
      },
    },
  },
})

if vim.fn.executable("typescript-language-server") == 1 then vim.lsp.enable("ts_ls") end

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

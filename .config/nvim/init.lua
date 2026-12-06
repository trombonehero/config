local config = vim.fn.stdpath("config")
local vimrc = vim.fn.stdpath("config") .. "/vimrc.vim"

vim.cmd.source(config .. "/plug.vim")
vim.cmd.source(config .. "/visual.vim")
vim.cmd.source(config .. "/vimrc.vim")

-- Set up code completion via LSP
vim.opt.completeopt = {'menu', 'menuone', 'noselect'}

local lsp_capabilities = vim.lsp.protocol.make_client_capabilities()
lsp_capabilities = require("cmp_nvim_lsp").default_capabilities(lsp_capabilities)

if vim.lsp.config.ruff.setup ~= nil then
  vim.lsp.config.ruff.setup({
    settings = { args = { "--select", "ALL" } }
  })
end

local on_attach = function(_, bufnr)
  local nmap = function(keys, func, desc)
    if desc then
      desc = "LSP: " .. desc
    end

    vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
  end

  -- Theme, colors and gui
  nmap("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
  nmap("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")

  nmap("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
  nmap("gr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")
  nmap("gI", vim.lsp.buf.implementation, "[G]oto [I]mplementation")
  nmap("<leader>D", vim.lsp.buf.type_definition, "Type [D]efinition")

  nmap("K", vim.lsp.buf.hover, "Hover Documentation")

  -- Create a command `:Format` local to the LSP buffer
  vim.api.nvim_buf_create_user_command(bufnr, "Format", function(_)
    vim.lsp.buf.format()
  end, { desc = "Format current buffer with LSP" })
end

require('mason').setup()
require('mason-lspconfig').setup()
require('mason-lspconfig').setup_handlers {
  function (server_name) -- default handler
    lspconfig[server_name].setup {
      capabilities = lsp_capabilities,
      on_attach = on_attach,
    }
  end,
}

vim.lsp.config('pyright', {
  settings = {
    pyright = {
      -- Excludes directories from scanning and diagnostic analysis
      exclude = { "**/.venv", "**/__pycache__", "~/.local/**" },
      venvPath = ".",
      venv = ".venv",
    },
    python = {
      analysis = {
        -- Prevents Pyright from treating the venv folder as a source code directory
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
      }
    }
  }
})

vim.lsp.config('ruff', {
  init_options = {
    settings = {
      exclude = {
        "~/.local/**",
        "/opt/local/**",
      }
    }
  }
})

local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup {
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-d>'] = cmp.mapping.scroll_docs(-4),
        ['<C-f>'] = cmp.mapping.scroll_docs(4),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<CR>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
        },
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
                luasnip.expand_or_jump()
            else
                fallback()
            end
        end, { 'i', 's' }),
    }),
    sources = {
        { name = 'nvim_lsp' },
        { name = 'luasnip' },
    },
}

-- Set up RGB colourization
require('colorizer').setup()

-- Set up Git status symbols
require('gitsigns').setup()

-- Set up outlining
require('outline').setup()

-- Set up tree view
require("nvim-tree").setup()

-- Set up debugging UI
require("dapui").setup({
  layouts = {
    {
      position = "left",
      size = 40,
      elements = {
        { id = "stacks",      size = 0.2 },
        { id = "scopes",      size = 0.6 },
        { id = "watches",     size = 0.1 },
        { id = "breakpoints", size = 0.1 },
      },
    },
    {
      position = "bottom",
      size = 10,
      elements = {
        { id = "console", size = 0.5 },
        { id = "repl",    size = 0.5 },
      },
    },
  },
})

vim.fn.sign_define('DapBreakpoint',{ text ='🟥', texthl ='', linehl ='', numhl =''})
vim.fn.sign_define('DapStopped',{ text ='➤', texthl ='', linehl ='', numhl =''})

-- Set up Python debugging
require("dap-python").setup("uv")
require("nvim-dap-virtual-text").setup({
  highlight_changed_variables = true,
  highlight_new_as_changed = true,
  show_stop_reason = true,
  commented = true,
  all_frames = true,
})

-- Set up Rust tools
require("rust-tools").setup()

-- Telescope key bindings
local telescope_builtins = require('telescope.builtin')
vim.keymap.set('n', '<leader>f', function()
  telescope_builtins.git_files({recurse_submodules = true})
end)
vim.keymap.set('n', '<leader>o', telescope_builtins.find_files, {})
vim.keymap.set('n', '<leader>g', telescope_builtins.live_grep, {})
vim.keymap.set('n', '<leader>b', telescope_builtins.buffers, {})
vim.keymap.set('n', '<leader>h', telescope_builtins.help_tags, {})

-- Enable trouble.vim
require("trouble").setup()

-- Allow moving Telescope queries to the Trouble window
local actions = require("telescope.actions")

require('telescope').setup {
  defaults = {
    pickers = {
      git_files = { recurse_submodules = true },
    },
  },
}

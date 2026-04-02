-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- General settings
vim.opt.relativenumber = true
vim.opt.number = true
vim.g.mapleader = " "

-- Enable true color support (important for Gruvbox)
vim.opt.termguicolors = true

-- Autocomplete key mappings (j/k in completion menu)
vim.api.nvim_set_keymap('i', 'j', 'pumvisible() ? "<C-n>" : "j"', { expr = true, noremap = true })
vim.api.nvim_set_keymap('i', 'k', 'pumvisible() ? "<C-p>" : "k"', { expr = true, noremap = true })

-- Disable comment continuation on new lines
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ "r", "o" })
  end,
})

vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

require("lazy").setup({
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function()
      require("gruvbox").setup({
        terminal_colors = true,
        undercurl = true,
        underline = true,
        bold = true,
        italic = {
          strings = false,
          emphasis = true,
          comments = true,
          operators = false,
          folds = true,
        },
        strikethrough = true,
        invert_selection = false,
        invert_signs = false,
        invert_tabline = false,
        invert_intend_guides = false,
        inverse = true,
        contrast = "medium",        -- try "hard" for stronger contrast
        palette_overrides = {},
        overrides = {},
        dim_inactive = false,
        transparent_mode = true,
      })
      vim.o.background = "dark"
      vim.cmd("colorscheme gruvbox")
    end,
  },

  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        hijack_cursor = true,
        view = { width = 35, side = "left" },
        update_cwd = true,
        sync_root_with_cwd = true,
      })
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true })
      vim.keymap.set("n", "<leader>E", function()
        vim.cmd("cd ~")
        vim.cmd("NvimTreeToggle")
      end, { noremap = true, silent = true })
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "gruvbox",
          icons_enabled = true,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { "filename" },
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      })
    end,
  },

  { "numToStr/Comment.nvim", config = function() require("Comment").setup() end },

  {
    "windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup({
        disable_filetype = { "TelescopePrompt", "vim" },
        enable_check_bracket_line = false,
      })
    end,
  },

  -- Formatter
  {
    "stevearc/conform.nvim",
    config = function()
      require("conform").setup({
        formatters_by_ft = {
          python = { "black" },
          rust = { "rustfmt" },
          go = { "gofmt" },
          cpp = { "clang_format" },
          c = { "clang_format" },
          java = { "google_java_format" },
          typescript = { "prettier" },
          javascript = { "prettier" },
          lua = { "stylua" },
          zig = { "zigfmt" },
        },
        format_on_save = { timeout_ms = 500, lsp_fallback = true },
      })
    end,
  },

  -- LSP + Completion
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')

      cmp.setup({
        snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'buffer' },
          { name = 'path' },
        }),
      })

      local capabilities = require('cmp_nvim_lsp').default_capabilities()

      vim.lsp.config('pyright', {
        capabilities = capabilities,
        settings = { python = { pythonPath = "/home/ziad/WebPython/bin/python3" } }
      })
      vim.lsp.enable('pyright')

      vim.lsp.config('gopls', { capabilities = capabilities })
      vim.lsp.enable('gopls')

      vim.lsp.config('clangd', { capabilities = capabilities })
      vim.lsp.enable('clangd')

      vim.lsp.config('ts_ls', { capabilities = capabilities })
      vim.lsp.enable('ts_ls')

      vim.lsp.config('zls', { capabilities = capabilities })
      vim.lsp.enable('zls')

      vim.lsp.config('dockerls', { capabilities = capabilities })
      vim.lsp.enable('dockerls')

      vim.lsp.config('jdtls', {
        capabilities = capabilities,
        cmd = { 'jdtls' },
        root_dir = require('lspconfig.util').root_pattern('.git', 'pom.xml', 'build.gradle', '.project'),
        settings = {
          java = {
            configuration = {
              runtimes = {{ name = "JavaSE-23", path = "/usr/lib/jvm/java-23-openjdk" }}
            }
          }
        }
      })
      vim.lsp.enable('jdtls')
    end,
  },

  -- Rust
  {
    "mrcjkb/rustaceanvim",
    version = "^5",
    lazy = false,
    config = function()
      vim.g.rustaceanvim = {
        server = { capabilities = require('cmp_nvim_lsp').default_capabilities() }
      }
    end,
  },

  { "L3MON4D3/LuaSnip", config = function() require("luasnip").setup({}) end },

  {
    "mbbill/undotree",
    config = function() vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle) end,
  },

  {
    "ThePrimeagen/harpoon",
    config = function()
      local mark = require("harpoon.mark")
      local ui = require("harpoon.ui")
      vim.keymap.set("n", "<leader>a", mark.add_file)
      vim.keymap.set("n", "<C-e>", ui.toggle_quick_menu)
      vim.keymap.set("n", "<C-h>", function() ui.nav_file(1) end)
      vim.keymap.set("n", "<C-j>", function() ui.nav_file(2) end)
      vim.keymap.set("n", "<C-k>", function() ui.nav_file(3) end)
      vim.keymap.set("n", "<C-l>", function() ui.nav_file(4) end)
    end,
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    main = "nvim-treesitter.config",
    config = function()
      require("nvim-treesitter.config").setup({
        ensure_installed = { "c", "rust", "javascript", "typescript", "go", "cpp", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "zig" },
        sync_install = false,
        auto_install = true,
        highlight = { enable = true },
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection = "gnn",
            node_incremental = "grn",
            scope_incremental = "grc",
            node_decremental = "grm",
          },
        },
        indent = { enable = true },
      })
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set('n', '<leader>pf', function() builtin.find_files({ cwd = vim.fn.getcwd() }) end)
      vim.keymap.set('n', '<C-p>', builtin.git_files)
      vim.keymap.set('n', '<leader>ps', function() builtin.find_files({ cwd = "~", hidden = true }) end)
      vim.keymap.set('n', '<leader>pg', function() builtin.live_grep({ cwd = vim.fn.getcwd() }) end)
    end,
  },

  {
    "akinsho/toggleterm.nvim",
    config = function()
      require("toggleterm").setup({
        open_mapping = [[<C-/>]],
        direction = "horizontal",
        size = 15,
      })
    end,
  },
})

-- Floating diagnostics on hover
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, {
      focusable = false,
      border = "rounded",
      source = "always",
      prefix = "",
      scope = "cursor",
    })
  end,
})
vim.o.updatetime = 500

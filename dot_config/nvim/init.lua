-- Define aliases.
local cmd = vim.cmd
local fn = vim.fn
local g = vim.g
local opt = vim.opt
local keymap = vim.keymap

opt.shell = "/bin/zsh"

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
g.mapleader = " "
g.maplocalleader = "\\"

-- Bootstrap lazy.nvim.
local lazypath = fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })

  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    fn.getchar()
    os.exit(1)
  end
end
opt.rtp:prepend(lazypath)

-- Setup lazy.nvim.
require("lazy").setup({
  spec = {
    -- Spawn a terminal in vim.
    {
      "akinsho/toggleterm.nvim",
      config = true,
      version = "*",
      opts = {
        open_mapping = [[<leader>t]],
        hide_numbers = true,
        autochdir = true,
        insert_mappings = false,
        terminal_mappings = false,
        direction = "horizontal",
      },
    },
    -- Pastel theme.
    {

      "catppuccin/nvim",
      name = "catppuccin",
      opts = {
        auto_integrations = true,
        flavour = "mocha",
      },
      version = "*",
    },
    -- Preview typst files in the browser.
    {
      "chomosuke/typst-preview.nvim",
      config = true,
      ft = "typst",
      version = "*",
      opts = {
        invert_colors = "auto",
        open_cmd = "",
        port = 7777,
      },
    },
    -- Autocompletion for LSP.
    { "hrsh7th/cmp-nvim-lsp" },
    { "hrsh7th/nvim-cmp" },
    -- Rust specific LSP.
    { "mrcjkb/rustaceanvim", version = "*", lazy = false },
    -- LSP installer.
    {
      "mason-org/mason-lspconfig.nvim",
      dependencies = {
        "mason-org/mason.nvim",
        "neovim/nvim-lspconfig",
      },
      opts = {
        ensure_installed = {
          "clangd",
          "cssls",
          "gopls",
          "jsonls",
          "lua_ls",
          "ruff",
          "superhtml",
          "svelte",
          "tailwindcss",
          "taplo",
          "texlab",
          "tinymist",
          "ty",
          "vtsls",
          "wgsl_analyzer",
          "yamlls",
        },
      },
      version = "*",
    },
    { "mason-org/mason.nvim", config = true, version = "*" },
    { "neovim/nvim-lspconfig", version = "*" },
    -- Autoindent.
    { "nmac427/guess-indent.nvim", config = true },
    -- File fuzzy finder.
    {
      "nvim-telescope/telescope.nvim",
      dependencies = { "nvim-lua/plenary.nvim" },
      version = "*",
    },
    -- Code highlighting.
    {
      "nvim-treesitter/nvim-treesitter",
      branch = "main",
      build = ":TSUpdate",
      lazy = false,
    },
    -- AI code completion configured to integrate with cmp.
    -- {
    --   "supermaven-inc/supermaven-nvim",
    --   opts = {
    --     keymaps = {
    --       accept_suggestion = "",
    --       clear_suggestion = "",
    --       accept_word = "",
    --     },
    --     disable_inline_completion = true,
    --   },
    -- },
    -- Code formatting on save.
    {
      "folke/conform.nvim",
      version = "*",
      opts = {
        format_on_save = {
          timeout_ms = 500,
        },
        default_format_opts = {
          lsp_format = "fallback",
        },
        formatters_by_ft = {
          -- Config files
          json = { "prettierd" },
          toml = { "taplo" },
          yaml = { "prettierd" },
          -- Frontend
          css = { "prettierd" },
          html = { "prettierd" },
          javascript = { "prettierd" },
          typescript = { "prettierd" },
          svelte = { "prettierd" },
          -- Scripting
          lua = { "stylua" },
          python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
          sh = { "shfmt" },
          -- Systems
          c = { "clang-format" },
          cpp = { "clang-format" },
          go = { "goimports", "gofmt" },
          rust = { "rustfmt" },
          -- Typesetting
          markdown = { "prettierd" },
          tex = { "latexindent" },
          typst = { lsp_format = "prefer" },
          -- Defaults
          ["*"] = { "injected" },
        },
        formatters = {
          stylua = {
            prepend_args = {
              "--indent-type",
              "Spaces",
              "--indent-width",
              "2",
              "--column-width",
              "100",
            },
          },
        },
      },
    },
    {
      "zapling/mason-conform.nvim",
      config = true,
      dependencies = {
        "mason-org/mason.nvim",
        "folke/conform.nvim",
      },
    },
  },
  checker = { enabled = true, frequency = 604800 },
})

-- Catppuccin colorscheme.
cmd.colorscheme("catppuccin")

-- Syntax highlighting and indentation with treesitter, installing parsers on first use.
local ts = require("nvim-treesitter")
local ts_available
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then
      return
    end
    local function start()
      if vim.api.nvim_buf_is_valid(args.buf) and pcall(vim.treesitter.start, args.buf, lang) then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end
    if vim.list_contains(ts.get_installed("parsers"), lang) then
      start()
      return
    end
    ts_available = ts_available or ts.get_available()
    if vim.list_contains(ts_available, lang) then
      ts.install(lang):await(function(err)
        if not err then
          vim.schedule(start)
        end
      end)
    end
  end,
})

-- Automatically reload edited files.
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  command = "if mode() != 'c' | checktime | endif",
  pattern = "*",
})

-- Add cmp_nvim_lsp capabilities settings to lspconfig before configuring language servers.
vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

-- Commands that get defined when an LSP is attached.
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP actions",
  callback = function(event)
    local opts = { buffer = event.buf }

    keymap.set("n", "K", "<cmd>lua vim.lsp.buf.hover()<cr>", opts)
    keymap.set("n", "<leader>d", "<cmd>lua vim.lsp.buf.definition()<cr>", opts)
    keymap.set("n", "<leader>D", "<cmd>lua vim.lsp.buf.declaration()<cr>", opts)
    keymap.set("n", "<leader>i", "<cmd>lua vim.lsp.buf.implementation()<cr>", opts)
    keymap.set("n", "<leader>o", "<cmd>lua vim.lsp.buf.type_definition()<cr>", opts)
    keymap.set("n", "<leader>r", "<cmd>lua vim.lsp.buf.references()<cr>", opts)
    keymap.set("n", "<leader>s", "<cmd>lua vim.lsp.buf.signature_help()<cr>", opts)
    keymap.set("n", "<leader>R", "<cmd>lua vim.lsp.buf.rename()<cr>", opts)
    keymap.set("n", "<leader>a", "<cmd>lua vim.lsp.buf.code_action()<cr>", opts)
  end,
})

-- Show diagnostics in a floating window when cursor is held.
opt.updatetime = 300
vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("diagnostic_float", { clear = true }),
  callback = function()
    vim.diagnostic.open_float(nil, {
      focusable = false,
      close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
      border = "rounded",
      source = true,
      prefix = " ",
      scope = "cursor",
    })
  end,
})

-- Typst LSP config.
vim.lsp.config("tinymist", {
  settings = {
    exportPdf = "onType",
    formatterMode = "typstyle",
    formatterPrintWidth = 100,
    formatterProseWrap = true,
    lint = {
      enabled = true,
      when = "onType",
    },
    semanticTokens = true,
  },
})

-- Automatically open the typst previewer when opening a typst file.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "typst",
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    if vim.b[args.buf].typst_preview_started then
      return
    end
    vim.b[args.buf].typst_preview_started = true
    vim.cmd("TypstPreview")
  end,
})

local cmp = require("cmp")
cmp.setup({
  sources = {
    -- { name = "supermaven" },
    { name = "nvim_lsp" },
  },
  snippet = {
    expand = function(args)
      vim.snippet.expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<S-Esc>"] = cmp.mapping.abort({ select = true }),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
})

-- Make sure rust analyzer works with esp32 toolchains.
g.rustaceanvim = {
  server = {
    cmd = { "rustup", "run", "stable", "rust-analyzer" },
  },
}

-- File navigation.
local builtin = require("telescope.builtin")
keymap.set("n", "<leader>ff", builtin.find_files, {})
keymap.set("n", "<leader>fg", builtin.live_grep, {})
keymap.set("n", "<leader>fb", builtin.buffers, {})
keymap.set("n", "<leader>fh", builtin.help_tags, {})

-- Go to center of page after page up/down.
keymap.set("n", "}", "<C-d>zz", { remap = false })
keymap.set("n", "{", "<C-u>zz", { remap = false })

-- Indenting settings. These get overwritten by guess-indent if the file isn't empty.
opt.shiftwidth = 4
opt.tabstop = 4
opt.expandtab = true
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    -- Set languages that have two space indent.
    if
      vim.list_contains(
        { "css", "html", "javascript", "typescript", "lua", "typst" },
        vim.bo[args.buf].filetype
      )
    then
      vim.opt_local.shiftwidth = 2
      vim.opt_local.tabstop = 2
    end
  end,
})

-- Display more line info in vim.
opt.number = true
opt.relativenumber = true
opt.ruler = true
opt.colorcolumn = "101"

-- Show trailing whitespace and tabs, and mark them red except for tabs in
-- filetypes that require them.
opt.list = true
opt.listchars = { tab = "» ", trail = "·" }
local function set_bad_whitespace_hl()
  vim.api.nvim_set_hl(0, "BadWhitespace", { bg = "red" })
end
set_bad_whitespace_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_bad_whitespace_hl })
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "FileType" }, {
  group = vim.api.nvim_create_augroup("bad_whitespace", { clear = true }),
  callback = function()
    if vim.w.bad_whitespace_match then
      pcall(fn.matchdelete, vim.w.bad_whitespace_match)
      vim.w.bad_whitespace_match = nil
    end
    if vim.bo.buftype ~= "" then
      return
    end
    local tabs_ok = vim.list_contains({ "go", "make" }, vim.bo.filetype)
    vim.w.bad_whitespace_match =
      fn.matchadd("BadWhitespace", tabs_ok and [[\s\+$]] or [[\s\+$\|\t]])
  end,
})

-- Make sure clipboard uses the system clipboard.
opt.clipboard = "unnamedplus"
-- Avoid clip.exe when inside an SSH session into WSL.
if fn.has("wsl") == 1 and not os.getenv("SSH_CONNECTION") then
  g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] = 'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
      ["*"] = 'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    },
    cache_enabled = 0,
  }
end

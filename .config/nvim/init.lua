vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

opt.list = true
opt.number = true
opt.title = true
opt.virtualedit = "onemore"
opt.smartindent = true
opt.visualbell = true
opt.showmatch = true
opt.wildmode = "list:longest"
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.wrapscan = true
opt.hlsearch = true
opt.splitbelow = true
opt.splitright = true
opt.fileencoding = "utf-8"
opt.backup = false
opt.swapfile = true
opt.autoread = true
opt.hidden = true
opt.showcmd = true
opt.backspace = { "indent", "eol", "start" }
opt.clipboard = "unnamedplus"
opt.termguicolors = true

vim.keymap.set("n", "<Esc><Esc>", "<cmd>nohlsearch<CR><Esc>", { silent = true })

local indent_group = vim.api.nvim_create_augroup("fileTypeIndent", { clear = true })
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  group = indent_group,
  pattern = { "*.js", "*.jsx", "*.ts", "*.tsx", "*.html", "*.css", "*.scss", "*.vue", "*.json" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.shiftwidth = 2
  end,
})

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  group = indent_group,
  pattern = "*.go",
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

-- エージェントなど外部からの変更を読み込み直す
local reload_group = vim.api.nvim_create_augroup("autoReload", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = reload_group,
  command = "silent! checktime",
})

require("lazy").setup({
  {
    "jpo/vim-railscasts-theme",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("railscasts")
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    config = function()
      require("nvim-tree").setup({
        disable_netrw = true,
        view = {
          signcolumn = "no",
        },
        filters = {
          git_ignored = false,
          dotfiles = false,
        },
        renderer = {
          highlight_git = "name",
          highlight_clipboard = "name",
          icons = {
            web_devicons = {
              file = {
                enable = false,
              },
              folder = {
                enable = false,
              },
            },
            padding = {
              icon = "",
              folder_arrow = "",
            },
            symlink_arrow = "",
            show = {
              file = false,
              folder = false,
              folder_arrow = false,
              git = false,
              modified = false,
              hidden = false,
              diagnostics = false,
              bookmarks = false,
            },
          },
        },
        update_focused_file = {
          enable = true,
        },
      })

      vim.keymap.set("n", "<C-n>", "<cmd>NvimTreeToggle<CR>", { silent = true })
    end,
  },
  {
    "romus204/tree-sitter-manager.nvim",
    lazy = false,
    config = function()
      require("tree-sitter-manager").setup({
        auto_install = true,
      })
      vim.treesitter.language.register("javascript", "javascriptreact")
      vim.treesitter.language.register("tsx", "typescriptreact")
    end,
  },
  {
    "neovim/nvim-lspconfig",
  },
  {
    "nickjvandyke/opencode.nvim",
    -- 確認したコミットに固定（2026-10-30、OpenCode v2対応）
    commit = "4851ae503585dc5142ad66a98e8952a74e1f7b3a",
    pin = true,
    config = function()
      vim.g.opencode_opts = {}

      -- 選択範囲（なければカーソル位置）を付けて質問する
      vim.keymap.set({ "n", "x" }, "<leader>oa",
        function() require("opencode").ask("@this: ") end,
        { desc = "OpenCode: 質問" })
      -- 用意された依頼（explain / fix / review / test など）から選ぶ
      vim.keymap.set({ "n", "x" }, "<leader>os",
        function() require("opencode").select() end,
        { desc = "OpenCode: 依頼を選ぶ" })
    end,
  },
})

-- Copilot のインライン補完（Neovim 標準機能）
vim.lsp.enable("copilot")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlineCompletion, args.buf) then
      vim.lsp.inline_completion.enable(true, { bufnr = args.buf })
      -- 候補を確定
      vim.keymap.set("i", "<C-l>", vim.lsp.inline_completion.get,
        { buffer = args.buf, desc = "Copilot: 候補を確定" })
      -- 別の候補に切り替え
      vim.keymap.set("i", "<C-g>", vim.lsp.inline_completion.select,
        { buffer = args.buf, desc = "Copilot: 次の候補" })
    end
  end,
})

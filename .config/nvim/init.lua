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
opt.swapfile = false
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
    "hrsh7th/nvim-cmp",
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
        }),
      })
    end,
  },
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "hrsh7th/nvim-cmp",
    },
    keys = {
      { "<C-c>c", "<cmd>CodeCompanionChat Toggle<CR>", desc = "Chat toggle" },
      { "<C-c>a", "<cmd>CodeCompanionActions<CR>", desc = "Actions" },
      { "<C-c>i", "<cmd>CodeCompanion<CR>", desc = "Inline", mode = "v" },
    },
    config = function()
      require("codecompanion").setup({
        adapters = {
          http = {
            anthropic = function()
              return require("codecompanion.adapters").extend("anthropic", {
                schema = {
                  model = {
                    default = "claude-opus-4-8",
                  },
                },
              })
            end,
          },
        },
        interactions = {
          inline = { adapter = "anthropic" },
          chat = {
            adapter = "anthropic",
            tools = {
              ["read_file"] = {
                opts = {
                  require_approval_before = false,
                },
              },
              ["run_command"] = {
                opts = {
                  require_cmd_approval = false,
                },
              },
              opts = {
                default_tools = { "agent" },
              },
            },
          },
          cmd = { adapter = "anthropic" },
        },
        display = {
          chat = {
            show_settings = true,
            icons = {
              sync_all = "",
              sync_diff = "",
              chat_context = "",
              chat_fold = "",
              tool_pending = "",
              tool_in_progress = "",
              tool_failure = "",
              tool_success = "",
            },
          },
        },
      })
    end,
  },
  {
    "carlos-algms/agentic.nvim",
    -- 確認したコミットに固定（2026-11-08）
    commit = "4750d6ce4298b3018dd67f975a1457afbeeaa09f",
    pin = true,  -- :Lazy update でも勝手に更新しない

    opts = {
      provider = "copilot-acp",
      debug = false,  -- 会話内容をログに残さない（初期値と同じだが明示しておく）
    },

    keys = {
      { "<leader>aa", function() require("agentic").toggle() end,
        mode = { "n", "v" }, desc = "Agentic: チャット開閉" },
      { "<leader>ac", function() require("agentic").add_selection_or_file_to_context() end,
        mode = { "n", "v" }, desc = "Agentic: 選択範囲/ファイルを文脈に追加" },
      { "<leader>an", function() require("agentic").new_session() end,
        desc = "Agentic: 新しいセッション" },
      { "<leader>ad", function() require("agentic").add_current_line_diagnostics() end,
        desc = "Agentic: この行の診断を追加" },
    },
  },
})

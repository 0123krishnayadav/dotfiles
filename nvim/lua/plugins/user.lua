-- Overrides on top of LazyVim. Language support comes from extras (lazyvim.json, :LazyExtras).
return {
  -- Same look as VS Code's default dark theme (colors/dark2026.lua)
  { "LazyVim/LazyVim", opts = { colorscheme = "dark2026" } },

  {
    "folke/snacks.nvim",
    opts = {
      -- Show dotfiles in file search, grep and the explorer (never .git). The explorer also shows
      -- gitignored files, grayed out as in VS Code; file search and grep skip them, as VS Code's
      -- do (Alt+i shows them there).
      picker = {
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true, ignored = true, exclude = { ".git", ".DS_Store" } },
        },
      },
      -- lazygit keeps the theme's colors (theme/lazygit.yml) instead of a theme Snacks makes from
      -- the colorscheme, so it looks the same in and out of Neovim
      lazygit = { configure = false },
    },
  },

  -- Inline git blame at the end of the current line, like GitLens (Space u B turns it off / on)
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
      current_line_blame_formatter = "<author>, <author_time:%R> · <summary>",
    },
  },

  -- Completion: Tab accepts (super-tab preset), Enter accepts too. Suggestions show only in the
  -- menu, as in VS Code, with no gray preview text at the cursor
  {
    "saghen/blink.cmp",
    opts = {
      keymap = { preset = "super-tab", ["<CR>"] = { "accept", "fallback" } },
      completion = { ghost_text = { enabled = false } },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      -- No gray types inside the code (Space u h shows them)
      inlay_hints = { enabled = false },
      servers = {
        bashls = {}, -- LazyVim has no bash extra
        -- No LSP formatting for TS/JS, JSON and YAML, so only prettier (with a config) formats them
        vtsls = {
          settings = {
            typescript = { format = { enable = false } },
            javascript = { format = { enable = false } },
          },
        },
        jsonls = { settings = { json = { format = { enable = false } } } },
        yamlls = { settings = { yaml = { format = { enable = false } } } },
      },
    },
  },
}

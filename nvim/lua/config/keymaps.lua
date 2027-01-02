-- Loaded on VeryLazy. LazyVim's defaults (Space shows them all via which-key):
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
local map = vim.keymap.set

-- macOS-style Cmd+S, read as <D-s> through the kitty keyboard protocol. Only reaches Neovim
-- when the terminal doesn't use it itself.
map({ "n", "i", "x" }, "<D-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- \ toggles the file tree (same as <leader>e). \ is also LazyVim's localleader; none of the
-- enabled extras map <localleader> keys, so it fires at once (an extra that does adds a short wait)
map("n", "\\", function()
  Snacks.explorer({ cwd = LazyVim.root() })
end, { desc = "Explorer (Root Dir)" })

-- Move the selection with J / K
map("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down", silent = true })
map("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up", silent = true })

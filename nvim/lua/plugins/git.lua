-- Git review like VS Code's Source Control: changed files listed on the left (Enter or
-- double-click opens one), its diff side by side on the right.
--   Space g v   changes not yet committed
--   Space g V   history of the current file
--   Space g q   close
-- Review a branch as its PR shows it: :DiffviewOpen main...HEAD
-- In the file list: Enter opens a file's diff and goes to it, o / l only show it.
-- \ toggles the list as it toggles the explorer: from the diff it goes to the list (shown again if
-- hidden), from the list it hides it.
-- Inside: Tab / Shift-Tab next / previous file, Space e back to the list, gf opens the real file
-- to edit, Ctrl-f / Ctrl-b scroll the diff from the list.
-- Staging, like lazygit's Space (Space itself is the leader key, so it's `-`):
--   in the file list   -  stages / unstages the whole file (diffview's own key)
--   in the diff        -  stages / unstages the line under the cursor, or the selected lines
--                         (gitsigns' stage_hunk: unstages when the lines are already staged)
-- History, like VS Code's: LazyVim's commit lists open the commit in diffview on Enter
-- (instead of `git checkout`, which left the branch or overwrote the file):
--   Space g l   commits of the repo        Space g f   commits of the current file
--   Space g L   commits of the cwd         Space g b   commits of the current line

-- The empty tree: what a repo's first commit is compared with, as it has no parent.
local EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"

-- Opens a history list's commit in diffview, the file it was listed for selected.
local function open_commit(picker, item)
  picker:close()
  if not (item and item.commit) then
    return
  end
  local has_parent = vim.system({ "git", "rev-parse", "--verify", "-q", item.commit .. "^" }, { cwd = item.cwd }):wait().code == 0
  local range = has_parent and (item.commit .. "^!") or (EMPTY_TREE .. ".." .. item.commit)
  local selected = item.file and (" --selected-file=" .. vim.fn.fnameescape(item.file)) or ""
  vim.cmd("DiffviewOpen " .. range .. selected)
end

return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diffview: changes" },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview: file history" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Diffview: close" },
    },
    opts = {
      view = { default = { layout = "diff2_horizontal" } }, -- side by side
      file_panel = { listing_style = "list" }, -- a flat list, not a folder tree
      keymaps = {
        view = {
          { "n", "-", "<cmd>.Gitsigns stage_hunk<cr>", { desc = "Stage / unstage this line" } },
          { "x", "-", ":Gitsigns stage_hunk<cr>", { desc = "Stage / unstage the selected lines" } },
          -- \ goes to the file list, as it opens the explorer in a normal window
          { "n", "\\", function() require("diffview.actions").focus_files() end, { desc = "Go to the file list" } },
        },
        -- Enter (or double-click) opens the file's diff and moves the cursor into it, as VS Code
        -- does; o and l only show it, the cursor staying in the list.
        file_panel = {
          { "n", "\\", function() require("diffview.actions").toggle_files() end, { desc = "Hide the file list" } },
          { "n", "<cr>", function() require("diffview.actions").focus_entry() end, { desc = "Open the diff and go to it" } },
          { "n", "<2-LeftMouse>", function() require("diffview.actions").focus_entry() end, { desc = "Open the diff and go to it" } },
        },
        file_history_panel = {
          { "n", "\\", function() require("diffview.actions").toggle_files() end, { desc = "Hide the file list" } },
          { "n", "<cr>", function() require("diffview.actions").focus_entry() end, { desc = "Open the diff and go to it" } },
          { "n", "<2-LeftMouse>", function() require("diffview.actions").focus_entry() end, { desc = "Open the diff and go to it" } },
        },
      },
    },
  },

  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        -- The commit lists open without the diff preview (Alt-p shows / hides it): drawing a big
        -- merge's diff froze the list for seconds in a large repo. When shown, it uses Neovim's
        -- plain diff colors, not Snacks' "fancy" diff, which draws every line itself (3.4 s for
        -- a 72k-line commit, 0.4 s plain). The changes and status lists keep both, their diffs
        -- being small.
        sources = {
          git_log = { confirm = open_commit, layout = { hidden = { "preview" } }, previewers = { diff = { style = "syntax" } } },
          git_log_file = { confirm = open_commit, layout = { hidden = { "preview" } }, previewers = { diff = { style = "syntax" } } },
          git_log_line = { confirm = open_commit, layout = { hidden = { "preview" } }, previewers = { diff = { style = "syntax" } } },
        },
      },
    },
  },
}

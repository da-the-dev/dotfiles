-- Git in the editor: changed lines in the sign column, hunk actions, blame (gitsigns), and a
-- review view for a branch or a file's history (diffview). Lazygit (<leader>gg) stays for the rest.

-- Diff of this branch against the remote's default branch (origin/HEAD), like a PR on GitHub
local function diff_branch()
  local out = vim.system({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" }, { text = true }):wait()
  local base = vim.trim(out.stdout or "")
  if out.code ~= 0 or base == "" then
    vim.notify("No origin/HEAD; set it with: git remote set-head origin --auto", vim.log.levels.WARN)
    return
  end
  vim.cmd("DiffviewOpen " .. base .. "...HEAD")
end

return {
  {
    "lewis6991/gitsigns.nvim",
    version = "*",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      -- also color the line number of a changed line, so the change still shows where an
      -- error or warning takes the sign column
      numhl = true,
      -- nvim's own diff, never `git diff`: that one goes through difftastic (git/.config/git/config),
      -- whose output gitsigns can't read, so no marks at all. Gitsigns reads this from 'diffopt',
      -- but misses it on nvim 0.13 (vim.opt.diffopt:get() is now a map, it expects a list).
      diff_opts = { internal = true },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end
        -- ]c / [c: next / previous change; in a diff window (diffview, :diffsplit) nvim's own
        for _, k in ipairs({ { "]c", "next" }, { "[c", "prev" } }) do
          map("n", k[1], function()
            if vim.wo.diff then
              vim.cmd.normal({ k[1], bang = true })
            else
              gs.nav_hunk(k[2])
            end
          end, (k[2] == "next" and "Next" or "Previous") .. " change")
        end
        map("n", "<leader>ghs", gs.stage_hunk, "Stage / unstage hunk")
        map("x", "<leader>ghs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage lines")
        map("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")
        map("x", "<leader>ghr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset lines")
        map("n", "<leader>ghp", gs.preview_hunk, "Preview hunk")
        map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
        map({ "o", "x" }, "ih", gs.select_hunk, "Inside hunk")
      end,
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<Cmd>DiffviewOpen<CR>", desc = "Diff: uncommitted changes" },
      { "<leader>gD", diff_branch, desc = "Diff: branch vs default branch (PR)" },
      { "<leader>gf", "<Cmd>DiffviewFileHistory %<CR>", desc = "File history" },
      { "<leader>gF", "<Cmd>DiffviewFileHistory<CR>", desc = "Branch history" },
    },
    opts = function()
      local close = { "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close diffview" } }
      return {
        keymaps = { view = { close }, file_panel = { close }, file_history_panel = { close } },
      }
    end,
  },

  {
    "f-person/git-blame.nvim",
    event = "VeryLazy",
    opts = {
      enabled = true,
      message_template = "<author> • <summary> • <date>",
      date_format = "%d %b %y @ %H:%M",
      virtual_text_column = 80,
      display_virtual_text = 1,
    },
  },
}

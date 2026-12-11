-- Finding files/text/symbols (telescope), the file explorer and outline sidebars (neo-tree),
-- buffer tabs (bufferline)
return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-ui-select.nvim",
    },
    init = function()
      -- first vim.ui.select call (code actions, interpreter picker, ...) loads telescope,
      -- whose ui-select extension then replaces vim.ui.select with a telescope popup
      vim.ui.select = function(...)
        require("telescope")
        return vim.ui.select(...)
      end
    end,
    keys = {
      { "<leader>ff", function() require("telescope.builtin").find_files() end, desc = "Find files" },
      { "<leader>fg", function() require("telescope.builtin").live_grep() end, desc = "Live grep" },
      { "<leader>fb", function() require("telescope.builtin").buffers() end, desc = "Buffers" },
      { "<leader>fh", function() require("telescope.builtin").help_tags() end, desc = "Help tags" },
      { "<leader>fk", function() require("telescope.builtin").keymaps() end, desc = "Keymaps (search by key or description)" },
      -- symbols (functions, classes, ...) come from the language server
      { "<leader>fs", function() require("telescope.builtin").lsp_document_symbols() end, desc = "Symbols in this file" },
      { "<leader>fS", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, desc = "Symbols in project" },
      -- call hierarchy of the function under the cursor (one level; jump to a result and repeat to go further)
      { "<leader>ci", function() require("telescope.builtin").lsp_incoming_calls() end, desc = "Calls to this function" },
      { "<leader>co", function() require("telescope.builtin").lsp_outgoing_calls() end, desc = "Calls from this function" },
      -- problems (errors, warnings) from language servers, linters and test results
      { "<leader>cd", function() require("telescope.builtin").diagnostics() end, desc = "Problems in open files" },
      { "<leader>cD", function() require("telescope.builtin").diagnostics({ bufnr = 0 }) end, desc = "Problems in this file" },
      {
        "<leader>cc",
        function() require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config"), prompt_title = "Config files" }) end,
        desc = "Config files",
      },
    },
    config = function()
      -- include hidden files and .gitignore, but skip .git and folders of installed packages and
      -- caches. Those are skipped by name: rg only reads .gitignore inside a git repo, so a
      -- project that isn't one had all of .venv listed.
      local skip = "!{.git,.venv,venv,node_modules,__pycache__,.mypy_cache,.pytest_cache,.ruff_cache}"
      require("telescope").setup({
        defaults = {
          vimgrep_arguments = {
            "rg", "--color=never", "--no-heading", "--with-filename",
            "--line-number", "--column", "--smart-case",
            "--hidden", "--glob", skip,
          },
        },
        pickers = {
          find_files = {
            find_command = { "rg", "--files", "--hidden", "--glob", skip },
          },
        },
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown() },
        },
      })
      require("telescope").load_extension("fzf")
      require("telescope").load_extension("ui-select")
      require("telescope").load_extension("scope")
    end,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    lazy = false, -- neo-tree lazy-loads itself; needed for `nvim <dir>` to open the tree
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "File explorer" },
      { "<leader>o", "<cmd>Neotree document_symbols right toggle<cr>", desc = "Outline" },
    },
    init = function()
      -- The outline keeps using the window it was opened from, and errors on every cursor move
      -- once that's closed. Point it at the window you're in when that shows the same file.
      -- Only when its window is gone or shows another file: opening the outline splits the
      -- file's window first, and taking that split made the first jump land in the outline.
      vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
        callback = function()
          local manager = package.loaded["neo-tree.sources.manager"]
          local ok, state = pcall(function() return manager.get_state("document_symbols") end)
          if not (ok and state and state.lsp_bufnr == vim.api.nvim_get_current_buf()) then return end
          local win = state.lsp_winid
          if not (win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == state.lsp_bufnr) then
            state.lsp_winid = vim.api.nvim_get_current_win()
          end
        end,
      })
    end,
    opts = {
      sources = { "filesystem", "buffers", "git_status", "document_symbols" }, -- defaults + outline
      document_symbols = {
        follow_cursor = true, -- outline highlights the symbol the cursor is in
        window = {
          mappings = {
            -- like Enter in the explorer: folds what has something inside, jumps to the rest
            -- (default: always jumps, which `o` still does; Space folds after a 1s wait for <leader> keys)
            ["<cr>"] = {
              function(state)
                local node = state.tree:get_node()
                state.commands[node:has_children() and "toggle_node" or "jump_to_symbol"](state)
              end,
              desc = "fold_or_jump",
            },
          },
        },
      },
      event_handlers = {
        -- neo-tree opens files with :buffer, which (unlike :edit) doesn't reuse the empty [No Name]
        -- buffer nvim starts with, so that stayed in the tab bar (neo-tree issue #2114). Drop it.
        {
          event = "file_opened",
          handler = function()
            local b = vim.fn.bufnr("#")
            if b > 0 and b ~= vim.api.nvim_get_current_buf() and vim.bo[b].buflisted and vim.bo[b].buftype == ""
              and vim.api.nvim_buf_get_name(b) == "" and not vim.bo[b].modified
              and vim.api.nvim_buf_line_count(b) == 1 and vim.api.nvim_buf_get_lines(b, 0, 1, false)[1] == ""
              and #vim.fn.win_findbuf(b) == 0 then
              vim.api.nvim_buf_delete(b, {})
            end
          end,
        },
      },
      -- show dotfiles (e.g. .config/) but hide .git; .gitignore'd files stay hidden
      filesystem = {
        filtered_items = {
          hide_dotfiles = false,
          hide_by_name = { ".git" },
        },
      },
    },
  },

  -- Open buffers shown as tabs across the top, like VSCode's tab bar
  {
    "akinsho/bufferline.nvim",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      -- in tab-bar order, which :bprevious/:bnext don't follow once tabs are reordered
      -- (replaces H/L = top/bottom of screen)
      { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
      { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      -- move the tab; takes a count (3<leader>bl). One step at a time: bufferline's own
      -- move by n swaps the two tabs instead of shifting the ones in between.
      { "<leader>bh", function() for _ = 1, vim.v.count1 do require("bufferline").move(-1) end end, desc = "Move tab left" },
      { "<leader>bl", function() for _ = 1, vim.v.count1 do require("bufferline").move(1) end end, desc = "Move tab right" },
      { "<leader>bp", "<cmd>BufferLinePick<cr>", desc = "Pick buffer by letter" },
      { "<leader>bx", "<cmd>BufferLinePickClose<cr>", desc = "Pick buffer to close" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close other buffers" },
      { "<leader>bH", "<cmd>BufferLineCloseLeft<cr>", desc = "Close buffers to the left" },
      { "<leader>bL", "<cmd>BufferLineCloseRight<cr>", desc = "Close buffers to the right" },
    },
    opts = {
      options = {
        -- closing tabs (mouse, <leader>bo/bH/bL/bx): close like <leader>bd (default is bdelete!, which discards changes)
        close_command = function(n) require("mini.bufremove").delete(n, false) end,
        right_mouse_command = function(n) require("mini.bufremove").delete(n, false) end,
        -- start the tab bar to the right of neo-tree, like VSCode
        -- (or to the left of the outline, when only that is open)
        offsets = {
          {
            filetype = "neo-tree",
            text = function()
              for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                if vim.b[vim.api.nvim_win_get_buf(w)].neo_tree_source == "filesystem" then return "Explorer" end
              end
              return "Outline"
            end,
            text_align = "left",
            separator = true,
          },
        },
      },
    },
  },

  -- Buffers belong to the tab page they were opened in (like VSCode's editor groups): the tab
  -- bar, <S-h>/<S-l> and <leader>fb show only this tab's. It hides the others by unlisting them;
  -- sessions keep them through the hooks in editor.lua.
  {
    "tiagovla/scope.nvim",
    lazy = false, -- must track buffers from the start
    opts = { restore_state = true }, -- after a session loads, put its buffers back in their tabs
    keys = {
      { "<leader>fB", "<cmd>Telescope scope buffers<cr>", desc = "Buffers in all tabs" },
    },
  },

  -- Close a buffer but keep the window layout (like closing a tab in VSCode);
  -- asks to save if there are unsaved changes
  {
    "nvim-mini/mini.bufremove",
    version = "*",
    keys = {
      { "<leader>bd", function() require("mini.bufremove").delete(0, false) end, desc = "Close buffer" },
    },
  },
}

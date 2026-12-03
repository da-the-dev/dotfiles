-- Jupyter notebooks with nbedit: a .ipynb opens as a Python buffer with `# %%` cells, saved outputs
-- show under them, markdown is rendered, and cells run in a kernel.
-- Needs: nvim's python host with jupyter_client (see config/options.lua), and ipykernel in the
-- project's interpreter.

-- nbedit maps no keys: these are for the notebook's buffer
local function nbedit_keys(buf)
  local nb = require("nbedit")
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
  end
  map("n", "<leader>ji", function() nb.start() end, "Start kernel (current interpreter)")
  map("n", "<leader>jI", nb.select_kernel, "Start kernel (pick interpreter)")
  map("n", "<leader>jj", function() nb.run_cell({ next = true }) end, "Run cell and go to next")
  map("n", "<leader>jc", function() nb.run_cell() end, "Run cell")
  map("n", "<leader>ja", nb.run_all, "Run all cells")
  map("n", "<leader>ju", nb.run_above, "Run cells above")
  map("n", "<leader>jb", nb.run_below, "Run this cell and below")
  map("n", "<leader>jl", nb.run_line, "Run line")
  map("x", "<leader>j", nb.run_selection, "Run selection")
  map("n", "<leader>jo", nb.show_output, "Show all output")
  map("n", "<leader>jd", nb.clear_output, "Clear cell output")
  map("n", "<leader>jD", nb.clear_all, "Clear all outputs")
  map("n", "<leader>jp", nb.open_external, "Open image / HTML output")
  map("n", "<leader>jx", nb.interrupt, "Interrupt kernel")
  map("n", "<leader>jR", nb.restart, "Restart kernel")
  map("n", "<leader>jk", nb.stop, "Stop kernel")
  map("n", "]j", function() nb.goto_cell(vim.v.count1) end, "Next cell")
  map("n", "[j", function() nb.goto_cell(-vim.v.count1) end, "Previous cell")
  map({ "x", "o" }, "ij", function() nb.select_cell(true) end, "Inside cell")
  map({ "x", "o" }, "aj", function() nb.select_cell(false) end, "Cell with its marker")
  map("n", "<leader>jn", function() nb.add_cell("below") end, "New cell below")
  map("n", "<leader>jN", function() nb.add_cell("above") end, "New cell above")
  map("n", "<leader>jm", nb.toggle_markdown, "Code / markdown cell")
  map("n", "<leader>jK", nb.inspect, "Kernel docs for the name under the cursor")
  map("n", "<leader>jv", nb.toggle_variables, "Variables panel")
  map("n", "<leader>js", nb.split_cell, "Split cell at cursor")
end

-- image.nvim needs ImageMagick and a terminal to draw in: not headless (scripts), and inside tmux
-- only with allow-passthrough on. Not on Windows: Windows Terminal has no kitty graphics.
-- Otherwise it's disabled instead of erroring; <leader>jp still works.
local images_supported = #vim.api.nvim_list_uis() > 0
  and vim.fn.has("win32") == 0
  and (vim.fn.executable("magick") == 1 or vim.fn.executable("convert") == 1)
  and (not vim.env.TMUX or vim.trim(vim.fn.system({ "tmux", "show", "-gv", "allow-passthrough" })) ~= "off")

return {
  -- Images in the terminal via Ghostty's (kitty) graphics protocol: notebook outputs, and
  -- images in markdown files. Needs ImageMagick (brew install imagemagick).
  {
    "3rd/image.nvim",
    version = "*",
    cond = images_supported,
    build = false, -- skip its luarocks "magick" library; processor below uses the magick CLI instead
    opts = {
      backend = "kitty",
      processor = "magick_cli", -- uses the `magick` command, no lua rock needed
      max_width = 100, -- in cells; huge images can crash the terminal
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true, -- hide images under popups (completion, hover)
      window_overlap_clear_ft_ignore = { "blink-cmp-menu", "blink-cmp-documentation", "" },
    },
  },

  {
    "da-the-dev/nbedit.nvim",
    dev = true, -- the checkout in ~/Documents/PROJECTS when there is one (config/lazy.lua)
    lazy = false, -- must be set up before a .ipynb is opened -- must be set up before a .ipynb is opened
    opts = {
      python = function() return require("python_env").current() end, -- the <leader>cv interpreter
      host_python = vim.g.python3_host_prog,
      hints = { output = "<leader>jo", image = "<leader>jp", html = "<leader>jp" },
      on_attach = nbedit_keys,
    },
    config = function(_, opts)
      require("nbedit").setup(opts)
      -- A finished cell's outputs are a change that typing didn't make, so autosave
      -- (config/autocmds.lua) doesn't see it: save them the same way, 500ms later
      local timers = {}
      vim.api.nvim_create_autocmd("User", {
        pattern = "NbeditOutputs",
        callback = function(ev)
          local buf = ev.data.buf
          timers[buf] = timers[buf] or vim.uv.new_timer()
          timers[buf]:stop()
          timers[buf]:start(500, 0, vim.schedule_wrap(function()
            if not vim.api.nvim_buf_is_valid(buf) then return end
            vim.api.nvim_buf_call(buf, function() vim.cmd("silent! lockmarks update") end)
          end))
        end,
      })
    end,
  },
}

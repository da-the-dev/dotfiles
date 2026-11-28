-- Jupyter notebooks. With the nbedit checkout (~/Documents/PROJECTS/nbedit.nvim): a .ipynb opens
-- as a Python buffer with `# %%` cells, saved outputs show under them, markdown is rendered, and
-- cells run in a kernel. Without it: jupytext converts the notebook, molten runs the cells.
-- Needs: nvim's python host with jupyter_client (see config/options.lua), ipykernel in the
-- project's interpreter; and for the old setup the `jupytext` CLI (uv tool install jupytext).

local nbedit_dir = vim.fn.expand("~/Documents/PROJECTS/nbedit.nvim")
local use_nbedit = vim.uv.fs_stat(nbedit_dir) ~= nil

-- nbedit maps no keys: these are the same <leader>j keys as with molten, for the notebook's buffer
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

-- Cell = lines between `# %%` markers. Returns first/last line of the cell under the cursor.
local function cell_range()
  local start = vim.fn.search("^# %%", "bcnW") -- marker at/above cursor
  local stop = vim.fn.search("^# %%", "nW") -- next marker below
  local is_markdown = start > 0 and vim.fn.getline(start):find("%[markdown%]") ~= nil
  return start + 1, (stop == 0 and vim.fn.line("$") or stop - 1), stop, is_markdown
end

local function run_cell(move_next)
  local first, last, next_marker, is_markdown = cell_range()
  if not is_markdown and first <= last then
    vim.fn.MoltenEvaluateRange(first, last)
  end
  if move_next and next_marker > 0 then
    vim.api.nvim_win_set_cursor(0, { math.min(next_marker + 1, vim.fn.line("$")), 0 })
  end
end

-- All code cells in the buffer as { first, last } line ranges (skips markdown and empty cells)
local function code_cells()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local markers = {}
  for i, line in ipairs(lines) do
    if line:match("^# %%") then markers[#markers + 1] = i end
  end
  local cells = {}
  for k, m in ipairs(markers) do
    local first, last = m + 1, (markers[k + 1] or #lines + 1) - 1
    local has_code = vim.iter(vim.list_slice(lines, first, last)):any(function(l) return l:match("%S") end)
    if not lines[m]:find("%[markdown%]") and has_code then cells[#cells + 1] = { first, last } end
  end
  return cells
end

-- Run all / above / below (like VSCode): "above" = cells before the current one,
-- "below" = the current cell and everything after it
local function run_cells(which)
  local here = vim.fn.search("^# %%", "bcnW") + 1 -- first line of the cursor's cell
  for _, c in ipairs(code_cells()) do
    if which == "all" or (which == "above" and c[1] < here) or (which == "below" and c[1] >= here) then
      vim.fn.MoltenEvaluateRange(c[1], c[2])
    end
  end
end

-- Start a kernel for the interpreter picked with <leader>cv (like VSCode's kernel = interpreter).
-- Writes a kernelspec pointing at that python into nvim's own data dir, not ~/Library/Jupyter.
local function start_kernel()
  local ok, running = pcall(vim.fn.MoltenRunningKernels, true)
  if ok and #running > 0 then
    vim.notify("Kernel already running for this buffer: " .. table.concat(running, ", ") .. "\nStop it with <leader>jk")
    return
  end
  local python = require("python_env").current()
  if vim.system({ python, "-c", "import ipykernel" }):wait().code ~= 0 then
    vim.notify(
      ("ipykernel isn't installed for %s\nInstall it with:\n  uv pip install --python %s ipykernel"):format(python, python),
      vim.log.levels.WARN
    )
    return
  end
  local name = "nvim-" .. vim.fn.sha256(python):sub(1, 8)
  local dir = vim.env.JUPYTER_PATH .. "/kernels/" .. name
  vim.fn.mkdir(dir, "p")
  vim.fn.writefile({
    vim.json.encode({
      argv = { python, "-m", "ipykernel_launcher", "-f", "{connection_file}" },
      display_name = "Python (" .. vim.fn.fnamemodify(python, ":~") .. ")",
      language = "python",
    }),
  }, dir .. "/kernel.json")
  vim.cmd("MoltenInit " .. name)
end

-- image.nvim needs ImageMagick and a terminal to draw in: not headless (scripts), and inside tmux
-- only with allow-passthrough on. Otherwise it's disabled instead of erroring; <leader>jp still works.
local images_supported = #vim.api.nvim_list_uis() > 0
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
      max_width = 100, -- in cells; molten recommends capping these, huge images can crash the terminal
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true, -- hide images under popups (completion, hover)
      window_overlap_clear_ft_ignore = { "blink-cmp-menu", "blink-cmp-documentation", "" },
    },
  },

  {
    dir = nbedit_dir,
    name = "nbedit.nvim",
    cond = use_nbedit,
    lazy = false, -- must be set up before a .ipynb is opened
    opts = {
      python = function() return require("python_env").current() end, -- the <leader>cv interpreter
      host_python = vim.g.python3_host_prog,
      hints = { output = "<leader>jo", image = "<leader>jp", html = "<leader>jp" },
      on_attach = nbedit_keys,
    },
    config = function(_, opts)
      require("nbedit").setup(opts)
      -- A finished cell's outputs are a change that typing didn't make, so autosave
      -- (config/autocmds.lua) doesn't see it: save them the same way, 500ms later, not in insert mode
      local timers = {}
      vim.api.nvim_create_autocmd("User", {
        pattern = "NbeditOutputs",
        callback = function(ev)
          local buf = ev.data.buf
          timers[buf] = timers[buf] or vim.uv.new_timer()
          timers[buf]:stop()
          timers[buf]:start(500, 0, vim.schedule_wrap(function()
            if not vim.api.nvim_buf_is_valid(buf) or vim.fn.mode():match("^i") then return end
            vim.api.nvim_buf_call(buf, function() vim.cmd("silent! lockmarks update") end)
          end))
        end,
      })
    end,
  },

  {
    "GCBallesteros/jupytext.nvim",
    cond = not use_nbedit,
    lazy = false, -- must be set up before a .ipynb is opened
    -- "percent" = `# %%` cells, `# %% [markdown]` for markdown; same format VSCode understands
    opts = { style = "percent" },
  },

  {
    "benlubas/molten-nvim",
    cond = not use_nbedit,
    version = "^1.0.0",
    lazy = false,
    build = ":UpdateRemotePlugins", -- registers molten's commands with nvim's python host
    init = function()
      vim.env.JUPYTER_PATH = vim.fn.stdpath("data") .. "/jupyter" -- where start_kernel() writes kernelspecs
      vim.g.molten_auto_open_output = false -- don't pop up a float when the cursor enters a cell
      vim.g.molten_virt_text_output = true -- show output below the cell, like VSCode
      vim.g.molten_wrap_output = true
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_image_provider = images_supported and "image.nvim" or "none" -- plots inline under the cell
    end,
    dependencies = { "3rd/image.nvim" },
    keys = {
      { "<leader>ji", start_kernel, desc = "Start kernel (current interpreter)" },
      { "<leader>jI", "<cmd>MoltenInit<cr>", desc = "Start kernel (pick / connect)" },
      { "<leader>jj", function() run_cell(true) end, desc = "Run cell and go to next" },
      { "<leader>jc", function() run_cell(false) end, desc = "Run cell" },
      { "<leader>ja", function() run_cells("all") end, desc = "Run all cells" },
      { "<leader>ju", function() run_cells("above") end, desc = "Run cells above" },
      { "<leader>jb", function() run_cells("below") end, desc = "Run this cell and below" },
      { "<leader>jl", "<cmd>MoltenEvaluateLine<cr>", desc = "Run line" },
      { "<leader>j", ":<C-u>MoltenEvaluateVisual<cr>gv<Esc>", mode = "x", desc = "Run selection" },
      { "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<cr>", desc = "Open output window" },
      { "<leader>jh", "<cmd>MoltenHideOutput<cr>", desc = "Hide output" },
      { "<leader>jd", "<cmd>MoltenDelete<cr>", desc = "Clear cell output" },
      { "<leader>jx", "<cmd>MoltenInterrupt<cr>", desc = "Interrupt kernel" },
      { "<leader>jR", "<cmd>MoltenRestart!<cr>", desc = "Restart kernel" },
      { "<leader>jk", "<cmd>MoltenDeinit<cr>", desc = "Stop kernel" },
      { "<leader>jp", "<cmd>MoltenImagePopup<cr>", desc = "Open plot in Preview" },
      { "]j", function() vim.fn.search("^# %%", "W") end, desc = "Next cell" },
      { "[j", function() vim.fn.search("^# %%", "bW") end, desc = "Previous cell" },
    },
  },
}

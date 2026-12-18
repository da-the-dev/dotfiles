-- VSCode "Dark Modern" = vscode.nvim (Dark+ syntax colors) + Dark Modern UI colors
-- (values from microsoft/vscode extensions/theme-defaults/themes/dark_modern.json)
return {
  {
    "Mofiqul/vscode.nvim",
    lazy = false,
    priority = 1000, -- load before other plugins so they pick up its highlights
    config = function()
      local dm = {
        editor = "#1F1F1F",        -- editor.background
        chrome = "#181818",        -- sideBar / statusBar / tab bar background
        border = "#2B2B2B",        -- sideBar.border, statusBar.border
        fg = "#CCCCCC",            -- editor.foreground
        muted = "#9D9D9D",         -- descriptionForeground
        linenr = "#6E7681",        -- editorLineNumber.foreground
        widget = "#202020",        -- editorWidget.background
        widget_border = "#454545", -- editorHoverWidget.border (VSCode default; Dark Modern keeps it)
      }
      -- Git marks in the sign column (gitsigns): Dark Modern's editorGutter.*Background.
      -- Staged marks: VSCode darkens them 50% (editorGutter.*SecondaryBackground), and so would
      -- gitsigns, but that is barely visible on this background; 25% here.
      local gutter = {
        Add = { "#2EA043", "#237832" },
        Change = { "#0078D4", "#005A9F" },
        Delete = { "#F85149", "#E81309" },
      }
      local git_signs = {}
      for name, kind in pairs({ Add = "Add", Change = "Change", Changedelete = "Change", Delete = "Delete", Topdelete = "Delete" }) do
        git_signs["GitSigns" .. name] = { fg = gutter[kind][1] }
        git_signs["GitSignsStaged" .. name] = { fg = gutter[kind][2] }
        git_signs["GitSignsStaged" .. name .. "Nr"] = { fg = gutter[kind][2] } -- else derived 50% darker
      end
      require("vscode").setup({
        style = "dark",
        color_overrides = {
          vscBack = dm.editor,
          vscFront = dm.fg,
          vscLineNumber = dm.linenr,
          vscPopupBack = dm.widget,
          vscPopupFront = dm.fg,
        },
        group_overrides = vim.tbl_extend("error", git_signs, {
          StatusLine = { fg = dm.fg, bg = dm.chrome },
          StatusLineNC = { fg = dm.muted, bg = dm.chrome },
          WinSeparator = { fg = dm.border, bg = "NONE" },
          TabLine = { fg = dm.muted, bg = dm.chrome },
          TabLineFill = { bg = dm.chrome },
          TabLineSel = { fg = dm.fg, bg = dm.editor },
          FloatBorder = { fg = dm.widget_border, bg = dm.widget },
          NeoTreeNormal = { fg = dm.fg, bg = dm.chrome },
          NeoTreeNormalNC = { fg = dm.fg, bg = dm.chrome },
          NeoTreeEndOfBuffer = { fg = dm.chrome, bg = dm.chrome },
          NeoTreeWinSeparator = { fg = dm.border, bg = dm.chrome },
        }),
      })
      vim.cmd.colorscheme("vscode")
    end,
  },

  -- Slightly dim every window but the current one (text and syntax colors fade toward the background)
  {
    "TaDaa/vimade",
    event = "VeryLazy",
    opts = {
      ncmode = "windows", -- dim by window, so a second split of the same file dims too
      fadelevel = 0.7,    -- 1 = no dimming, 0 = invisible
    },
  },
}

-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

local colors = dofile(vim.g.base46_cache .. "colors")

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "catppuccin",
  transparency = true,
  -- hl_override = {
  --   {"LineNr"} = {
  --     guifg = "#7f849c"
  --   }
  -- }
  hl_add = {
    FlashMatch1 = {
      bg = colors.grey_fg2,
      fg = colors.blue
    },
    FlashCurrent1 = {
      bg = colors.grey_fg2,
      fg = colors.green,
    },
    FlashLabel1 = {
      bg = colors.grey_fg2,
      fg = colors.red
    },
  },
  hl_override = {
    Comment = { italic = true, fg = colors.grey_fg2 },
    ["@comment"] = { italic = true, fg = colors.grey_fg2 },
    LineNr = {
      fg = colors.grey_fg2,
    },
    TelescopeSelection = {
        fg = colors.black,
        bg = colors.blue
    },
    Visual = {
        bg = colors.one_bg3
    }
  },
}

-- M.nvdash = { load_on_startup = true }
-- M.ui = {
--       tabufline = {
--          lazyload = false
--      }
-- }

return M

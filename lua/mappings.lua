require "nvchad.mappings"

local wk = require("which-key")
wk.add({
    { "<leader>a",  group = "ai" },      -- group
    { "<leader>f",  group = "finder" },  -- group
    { "<leader>g",  group = "git" },     -- group
    { "<leader>l",  group = "LSP" },     -- group
    { "<leader>lw", group = "workspace" }, -- group
    { "<leader>t",  group = "terminal" }, -- group
    { "<leader>u",  group = "UI" },      -- group
    { "<leader>c",  group = "NvChad" },  -- group
    { "<leader>w",  group = "window" },  -- group
    { "<leader>h",  group = "harpoon" }, -- group
})

-- add yours here

local map = vim.keymap.set
-- Disable mappings
local nomap = vim.keymap.del

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map("n", "<leader>wh", "<C-w>h", { desc = "Move Left" })
map("n", "<leader>wj", "<C-w>j", { desc = "Move Down" })
map("n", "<leader>wk", "<C-w>k", { desc = "Move Up" })
map("n", "<leader>wl", "<C-w>l", { desc = "Move Right" })
map("n", "<leader>wc", "<C-w>c", { desc = "Close" })
map("n", "<leader>w=", "<C-w>=", { desc = "Avg" })
map("n", "<leader>ws", "<C-w>s", { desc = "Horizontal Split" })
map("n", "<leader>wv", "<C-w>v", { desc = "Vertical Split" })

map("n", "\\", "<C-w>s", { desc = "Horizontal Split" })
map("n", "|", "<C-w>v", { desc = "Vertical Split" })

local function term_move_window(direction)
    return function()
        vim.cmd.stopinsert()      -- 退出终端模式
        vim.cmd.wincmd(direction) -- 移动窗口
    end
end

map('t', '<C-h>', term_move_window('h'), { desc = 'Move to left window' })
map('t', '<C-l>', term_move_window('l'), { desc = 'Move to right window' })
map('t', '<C-j>', term_move_window('j'), { desc = 'Move to down window' })
map('t', '<C-k>', term_move_window('k'), { desc = 'Move to up window' })

nomap("n", "<leader>rn")
map("n", "<leader>un", "<cmd>set rnu!<CR>", { desc = "toggle relative number" })

nomap("n", "<leader>ch")
map("n", "<leader>uh", "<cmd>NvCheatsheet<CR>", { desc = "toggle nvcheatsheet" })

map('v', '<C-j>', ":m '>+1<CR>gv", { desc = 'Move line(s) down' })
map('v', '<C-k>', ":m '<-2<CR>gv", { desc = 'Move line(s) up' })
map('v', '<', "<gv", { desc = 'Move left (decrease indent)' })
map('v', '>', ">gv", { desc = 'Move right (increase indent)' })

-- global lsp
nomap("n", "<leader>ds")

-- finder

nomap("n", "<leader>pt")
nomap("n", "<leader>ma")
nomap("n", "<leader>cm")

map("n", "<leader>fH", function()
    require("nvchad.themes").open()
end, { desc = "telescope nvchad themes" })
map("n", "<leader>fw", "<cmd>Telescope live_grep<CR>", { desc = "telescope live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "telescope find buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "telescope help page" })
map("n", "<leader>fm", "<cmd>Telescope marks<CR>", { desc = "telescope find marks" })
map("n", "<leader>fo", "<cmd>Telescope oldfiles<CR>", { desc = "telescope find oldfiles" })
map("n", "<leader>fz", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "telescope find in current buffer" })
map("n", "<leader>gm", "<cmd>Telescope git_commits<CR>", { desc = "telescope git commits" })
map("n", "<leader>gt", "<cmd>Telescope git_status<CR>", { desc = "telescope git status" })
map("n", "<leader>ft", "<cmd>Telescope terms<CR>", { desc = "telescope pick hidden term" })

-- nvimtree
nomap("n", "<C-n>")
nomap("n", "<leader>e")

-- terminal
nomap("n", "<leader>h")
nomap("n", "<leader>v")

map("n", "<leader>th", function()
    require("nvchad.term").new { pos = "sp" }
end, { desc = "terminal new horizontal term" })

map("n", "<leader>tv", function()
    require("nvchad.term").new { pos = "vsp" }
end, { desc = "terminal new vertical term" })

-- toggleable
nomap({ "n", "t" }, "<A-v>")
nomap({ "n", "t" }, "<A-h>")
nomap({ "n", "t" }, "<A-i>")
-- Comment
nomap("n", "<leader>/")
nomap("v", "<leader>/")


-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

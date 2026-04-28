return {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
        {"<leader>ha", function() require("harpoon"):list():add() end, desc="Add"},
        {"<leader>he", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc="Edit"},
        {"<leader>h1", function() require("harpoon"):list():select(1) end, desc="Go to 1"},
        {"<leader>h2", function() require("harpoon"):list():select(2) end, desc="Go to 2"},
        {"<leader>h3", function() require("harpoon"):list():select(3) end, desc="Go to 3"},
        {"<leader>h4", function() require("harpoon"):list():select(4) end, desc="Go to 4"},
        {"<leader>h5", function() require("harpoon"):list():select(5) end, desc="Go to 5"},
        {"<leader>h6", function() require("harpoon"):list():select(6) end, desc="Go to 6"},
        {"<leader>h7", function() require("harpoon"):list():select(7) end, desc="Go to 7"},
        {"<leader>h8", function() require("harpoon"):list():select(8) end, desc="Go to 8"},
        {"<leader>h9", function() require("harpoon"):list():select(9) end, desc="Go to 9"},
    },
    opts = {}
}

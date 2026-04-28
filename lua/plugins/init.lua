return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            {
                "windwp/nvim-projectconfig",
                event = "VeryLazy",
                opts = {
                    -- autocmd = true,
                },
            },
        },
    },
    {
        "nvim-tree/nvim-tree.lua",
        enabled = false,
    },
    {
        "stevearc/conform.nvim",
        -- event = 'BufWritePre', -- uncomment for format on save
        opts = require "configs.conform",
    },

    -- These are some examples, uncomment them if you want to see them work!
    {
        "neovim/nvim-lspconfig",
        config = function()
            require "configs.lspconfig"
        end,
    },

    -- test new blink
    { import = "nvchad.blink.lazyspec" },

    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ':TSUpdate',
        opts = {
            ensure_installed = {
                "vim",
                "lua",
                "vimdoc",
                "html",
                "css",
                "vue",
                "c_sharp",
                "python",
                "javascript",
                "typescript",
                "dart"
            },
        },
    },
}

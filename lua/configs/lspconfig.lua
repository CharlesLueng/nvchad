require("nvchad.configs.lspconfig").defaults()
require "lspconfig"
-- 全局 LspAttach 自动命令，为所有 LSP 客户端设置映射
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics

        local bufnr = args.buf
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if not client then return end

        local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        local nomap = function(mode, lhs)
            vim.keymap.del(mode, lhs, { buffer = bufnr })
        end

        nomap("n", "<leader>ra")
        nomap("n", "<leader>wa")
        nomap("n", "<leader>wr")
        nomap("n", "<leader>wl")

        map("n", "<leader>lwa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
        map("n", "<leader>lwr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")

        map("n", "<leader>lwl", function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, "List workspace folders")

        map("n", "<Leader>lws", function()
            require("telescope.builtin").lsp_workspace_symbols()
        end, "Workspace Symbols")

        -- LSP Mappings (使用 Telescope 版本)
        map("n", "K", vim.lsp.buf.hover, "LSP Hover")
        map("n", "gd", function()
            require("telescope.builtin").lsp_definitions()
        end, "Go to Definition")
        map("n", "gD", function()
            require("telescope.builtin").lsp_declarations()
        end, "Go to Declaration")
        map("n", "gi", function()
            require("telescope.builtin").lsp_implementations()
        end, "Go to Implementation")
        map("n", "gr", function()
            require("telescope.builtin").lsp_references()
        end, "Go to References")
        map("n", "gy", function()
            require("telescope.builtin").lsp_type_definitions()
        end, "Go to Type Definition")

        -- LSP Leader Mappings (<Leader> = 空格键)
        map("n", "<Leader>la", function()
            -- require("telescope.builtin").lsp_code_actions()
            require("tiny-code-action").code_action()
        end, "LSP Code Action")
        map("n", "<Leader>lR", function()
            require("telescope.builtin").lsp_references()
        end, "Go to References (Leader)")
        map("n", "<Leader>lr", require "nvchad.lsp.renamer", "LSP Rename")
        map("n", "<Leader>ls", function()
            require("telescope.builtin").lsp_document_symbols()
        end, "Document Symbols")
        map("n", "<Leader>lf", function()
            vim.lsp.buf.format { async = true }
        end, "Format Document")
        map("n", "<Leader>lo", function()
            require("telescope.builtin").lsp_document_symbols()
        end, "Document Outline (Telescope)")
    end,
})

-- 配置 LSP 服务器（Vue 相关服务器由动态配置处理）
local servers = { "html", "cssls", "lua_ls", "pylsp" }

vim.lsp.enable(servers)

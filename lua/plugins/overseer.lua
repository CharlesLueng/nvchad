return {
    'stevearc/overseer.nvim',
    keys = {
        { "<leader>rr", "<cmd>OverseerRun<CR>",    desc = "run task" },
        { "<leader>ro", "<cmd>OverseerToggle<CR>", desc = "task toggle" },
    },
    ---@module 'overseer'
    ---@type overseer.SetupOpts
    opts = {
        templates = {"dotnet"},
        task_list = {
            direction = "right",
        }
    },
}

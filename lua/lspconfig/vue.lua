-- Vue LSP 配置（支持 Vue 2 / Vue 3 自动检测）
-- 参考: https://github.com/vuejs/language-tools/wiki/Neovim

local vue_detector = require "lspconfig.vue_detector"
local vue_info = vue_detector.detect()

-- 启用 LSP 服务器

-- 获取 vue-language-server 路径
-- 对于 NvChad 用户，$MASON 不可用，需要使用 stdpath
-- local vue_language_server_path = vue_info.server_path
--   or vim.fn.stdpath "data" .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

local vue_language_server_path = vim.fn.stdpath "data" .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

if vue_info.version == 2 then
    vue_language_server_path = vim.fn.stdpath "data" .. "/mason/packages/vue-language-server@3.0.8/node_modules/@vue/language-server"
end

-- Vue 插件配置（用于 vtsls）
local vue_plugin = {
  name = "@vue/typescript-plugin",
  location = vue_language_server_path,
  languages = { "vue" },
  configNamespace = "typescript",
}

-- vtsls 配置（支持 Vue 2 和 Vue 3）
vim.lsp.config("vtsls", {
  -- cmd = { "vtsls", "--stdio" },
  filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
  -- root_dir = function(fname)
  --   return vim.fs.root(fname, { "package.json", ".git" }) or vim.fn.getcwd()
  -- end,
  settings = {
    vtsls = {
      tsserver = {
        globalPlugins = {
          vue_plugin,
        },
      },
    },
  },
})

-- vue_ls 配置（使用 on_init 处理器转发 TypeScript 请求）
local vue_ls_config = {
  cmd = vue_detector.get_server_command(),
  -- cmd = {"vue-language-server@3.0.8", "--stdio"},

  filetypes = { "vue"},
  -- root_dir = function(fname)
  --   return vim.fs.root(fname, { "package.json", ".git" }) or vim.fn.getcwd()
  -- end,
  on_init = function(client)
    client.handlers["tsserver/request"] = function(_, result, context)
      local vtsls_clients = vim.lsp.get_clients({ bufnr = context.bufnr, name = "vtsls" })

      if #vtsls_clients == 0 then
        vim.notify("Could not find `vtsls` lsp client, `vue_ls` would not work without it.", vim.log.levels.ERROR)
        return
      end

      local ts_client = vtsls_clients[1]
      local param = unpack(result)
      local id, command, payload = unpack(param)

      ts_client:exec_cmd({
        title = "vue_request_forward",
        command = "typescript.tsserverRequest",
        arguments = { command, payload },
      }, { bufnr = context.bufnr }, function(_, r)
        local response = r and r.body
        local response_data = { { id, response } }
        client:notify("tsserver/response", response_data)
      end)
    end
  end,
}

-- 应用 vue_ls 配置
vim.lsp.config("vue_ls", vue_ls_config)



vim.lsp.enable("vue_ls")
vim.lsp.enable("vtsls")


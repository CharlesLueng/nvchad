-- Vue 版本和语言服务器检测模块
-- 支持 Vue 2 / Vue 3 自动检测和手动覆盖

local M = {}

-- 检测结果缓存
local cache = {
  version = nil,
  server_path = nil,
  project_root = nil,
}

-- 清除缓存（当切换项目时调用）
function M.clear_cache()
  cache = {
    version = nil,
    server_path = nil,
    project_root = nil,
  }
end

-- 查找项目根目录（包含 package.json 或 .git）
local function find_project_root()
  local cwd = vim.fn.getcwd()
  local current = cwd

  while current ~= "" and current ~= "/" do
    -- 检查 package.json
    if vim.fn.filereadable(current .. "/package.json") == 1 then
      return current
    end
    -- 检查 .git 目录
    if vim.fn.isdirectory(current .. "/.git") == 1 then
      return current
    end
    -- 向上级目录查找
    local parent = vim.fn.fnamemodify(current, ":h")
    if parent == current then
      break
    end
    current = parent
  end

  return cwd
end

-- 解析 package.json 获取 Vue 版本
local function parse_vue_version(package_json_path)
  local ok, content = pcall(vim.fn.readfile, package_json_path)
  if not ok then
    return nil
  end

  local json_str = table.concat(content, "\n")
  local ok_parse, data = pcall(vim.json.decode, json_str)
  if not ok_parse or type(data) ~= "table" then
    return nil
  end

  -- 检查 dependencies
  if data.dependencies then
    local vue_dep = data.dependencies.vue
    if vue_dep then
      -- 解析版本号
      local version = vue_dep:match("^%D*(%d+)")
      if version then
        return tonumber(version)
      end
    end
  end

  -- 检查 devDependencies
  if data.devDependencies then
    local vue_dep = data.devDependencies.vue
    if vue_dep then
      local version = vue_dep:match("^%D*(%d+)")
      if version then
        return tonumber(version)
      end
    end
  end

  return nil
end

-- 检测项目中的语言服务器路径
local function detect_project_server(root_dir, version)
  local server_paths = {}

  if version == 2 then
    -- Vue 2 可能的服务器路径
    table.insert(server_paths, root_dir .. "/node_modules/vetur-server")
    table.insert(server_paths, root_dir .. "/node_modules/@vue/language-server")
  else
    -- Vue 3 的服务器路径
    table.insert(server_paths, root_dir .. "/node_modules/@vue/language-server")
  end

  for _, path in ipairs(server_paths) do
    if vim.fn.isdirectory(path) == 1 then
      return path
    end
  end

  return nil
end

-- 获取 Mason 安装的语言服务器路径
local function get_mason_server_path(version)
  local mason_base = vim.fn.stdpath "data" .. "/mason/packages"

  if version == 2 then
    -- Vue 2 使用 vetur
    local vetur_paths = {
      mason_base .. "/vetur/node_modules/vetur-server",
    }
    for _, path in ipairs(vetur_paths) do
      if vim.fn.isdirectory(path) == 1 then
        return path
      end
    end
  else
    -- Vue 3 使用 vue-language-server
    local volar_paths = {
      mason_base .. "/vue-language-server@3/node_modules/@vue/language-server",
      mason_base .. "/vue-language-server/node_modules/@vue/language-server",
    }
    for _, path in ipairs(volar_paths) do
      if vim.fn.isdirectory(path) == 1 then
        return path
      end
    end
  end

  return nil
end

-- 主检测函数
-- 返回: {
--   version: 2 | 3,
--   server_path: string | nil,
--   project_root: string,
--   source: "override" | "package" | "default"
-- }
function M.detect()
  -- 检查手动覆盖
  if vim.g.vue_version_override then
    local override_version = tonumber(vim.g.vue_version_override)
    if override_version == 2 or override_version == 3 then
      local root = find_project_root()
      local server_path = detect_project_server(root, override_version)

      return {
        version = override_version,
        server_path = server_path,
        project_root = root,
        source = "override",
      }
    end
  end

  -- 检查缓存
  local current_root = find_project_root()
  if cache.project_root == current_root and cache.version then
    return {
      version = cache.version,
      server_path = cache.server_path,
      project_root = cache.project_root,
      source = "cache",
    }
  end

  -- 从 package.json 检测
  local package_json = current_root .. "/package.json"
  local version = parse_vue_version(package_json)

  -- 默认使用 Vue 3
  if not version or (version ~= 2 and version ~= 3) then
    version = 3
  end

  -- 检测服务器路径
  local server_path = detect_project_server(current_root, version)
    or get_mason_server_path(version)

  -- 更新缓存
  cache.version = version
  cache.server_path = server_path
  cache.project_root = current_root

  return {
    version = version,
    server_path = server_path,
    project_root = current_root,
    source = "package",
  }
end

-- 获取用于 vtsls 的 vue plugin 配置
function M.get_vue_plugin()
  local info = M.detect()
  if not info.server_path then
    return nil
  end

  return {
    name = "@vue/typescript-plugin",
    location = info.server_path,
    languages = { "vue" },
    configNamespace = "typescript",
  }
end

-- 获取可执行的 Vue 语言服务器命令
-- 返回 { "node", path, "--stdio" } 或 { "vue-language-server", "--stdio" }
function M.get_server_command()
  local info = M.detect()
  local version = info.version


  -- 优先使用项目内的服务器
  -- if info.server_path then
  --
  --   local server_js = info.server_path .. "\\bin\\vue-language-server.js"
  --
  --   vim.notify(server_js .. "123")
  --
  --   if vim.fn.filereadable(server_js) == 1 then
  --     -- return { server_js, "--stdio" }
  --     return { "vue-language-server@3.0.8", "--stdio" }
  --     -- return { "node", server_js}
  --   end
  -- end

  -- 回退到 Mason 安装的服务器
  local mason_base = vim.fn.stdpath "data" .. "/mason/packages"

  if version == 2 then

    local vue_ls = mason_base .. "/vue-language-server/node_modules/@vue/language-server/bin/vue-language-server.js"
    if vim.fn.filereadable(vue_ls) == 1 then
      return { "vue-language-server@3.0.8", "--stdio" }
      -- return { "node", vue_ls, "--stdio" }
    end
  else
    -- Vue 3: 检查 vue-language-server@3 或 vue-language-server
    return { "vue-language-server", "--stdio" }
    -- local volar_server_3 = mason_base .. "/vue-language-server@3/node_modules/@vue/language-server/bin/vue-language-server.js"
    -- if vim.fn.filereadable(volar_server_3) == 1 then
    --   return { "node", volar_server_3, "--stdio" }
    -- end
    --
    -- local volar_server = mason_base .. "/vue-language-server/node_modules/@vue/language-server/bin/vue-language-server.js"
    -- if vim.fn.filereadable(volar_server) == 1 then
    --   return { "node", volar_server, "--stdio" }
    -- end
  end

  -- 最终回退：假设 vue-language-server 在 PATH 中
  return { "vue-language-server", "--stdio" }
end

return M

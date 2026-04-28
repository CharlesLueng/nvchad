---@type overseer.TemplateFileProvider
return {
  generator = function(opts)
    local tasks = {}

    --- 查找 .sln 文件
    ---@param opts table 包含 dir 字段的选项
    ---@return string[] .sln 文件路径列表
    local function find_sln_files(opts)
      -- 策略1: 使用 fd 命令（最快，支持扩展名过滤）
      if vim.fn.executable("fd") == 1 then
        local result = vim.system({ "fd", "-e", "sln", "-t", "f", "--max-depth", "5" }, {
          cwd = opts.dir,
          text = true,
        }):wait()
        if result.code == 0 and result.stdout then
          local files = {}
          for line in result.stdout:gmatch("[^\r\n]+") do
            if line ~= "" then
              table.insert(files, vim.fs.joinpath(opts.dir, line))
            end
          end
          if #files > 0 then
            return files
          end
        end
      end

      -- 策略2: vim.fs.find 回退方案（纯 Lua 实现）
      local found = vim.fs.find(function(name)
        return name:match("%.sln$")
      end, { path = opts.dir, limit = 100 })

      return found
    end

    --- 解析解决方案中的项目列表
    ---@param sln_file string 解决方案文件路径
    ---@return table[] 项目列表，每个元素包含 name 和 path 字段
    local function parse_solution_projects(sln_file)
      local result = vim.system({ "dotnet", "sln", "list", sln_file }, {
        text = true,
      }):wait()

      if result.code ~= 0 then
        return {}
      end

      local projects = {}
      local lines = vim.split(result.stdout or "", "\n")

      -- 跳过前2行头部（"Project" 和分隔线）
      for i = 3, #lines do
        local line = vim.trim(lines[i])
        if line ~= "" and line:match("%.csproj$") then
          -- 获取项目文件名（不含路径和扩展名）
          local name = vim.fn.fnamemodify(line, ":t:r")
          table.insert(projects, {
            name = name,
            path = line,
          })
        end
      end

      return projects
    end

    --- 判断是否为 Web/API 项目
    ---@param project table 包含 name 字段的项目信息
    ---@return boolean
    local function is_web_project(project)
      local keywords = { "api", "web" }
      local name_lower = project.name:lower()
      for _, keyword in ipairs(keywords) do
        if name_lower:find(keyword) then
          return true
        end
      end
      return false
    end

    --- 获取解决方案所在目录
    ---@param sln_file string 解决方案文件路径
    ---@return string 解决方案所在目录
    local function get_solution_dir(sln_file)
      if sln_file:find("^/") or sln_file:find("^[A-Za-z]:") then
        -- 绝对路径
        return vim.fn.fnamemodify(sln_file, ":h")
      end
      -- 相对路径，基于 opts.dir
      return vim.fs.joinpath(opts.dir, vim.fn.fnamemodify(sln_file, ":h"))
    end

    -- 主逻辑：查找解决方案并生成任务
    local sln_files = find_sln_files(opts)

    if #sln_files == 0 then
      return {}
    end

    -- 使用第一个找到的解决方案文件
    local sln_file = sln_files[1]
    local sln_dir = get_solution_dir(sln_file)

    -- 解析项目列表
    local projects = parse_solution_projects(sln_file)

    vim.notify("123123")

    -- 为每个 Web/API 项目生成任务
    for _, project in ipairs(projects) do
      if is_web_project(project) then
        local project_path = vim.fs.joinpath(sln_dir, project.path)

        -- dotnet run 任务
        table.insert(tasks, {
          name = string.format("dotnet run: %s", project.name),
          builder = function(params)
            return {
              cmd = { "dotnet", "run", "--project", project_path },
              components = { "default" },
            }
          end,
        })

        -- dotnet publish 任务
        table.insert(tasks, {
          name = string.format("dotnet publish: %s", project.name),
          builder = function(params)
            return {
              cmd = { "dotnet", "publish", "-c", "Release", "--project", project_path },
              components = { "default" },
            }
          end,
        })
      end
    end

    return tasks
  end,

  -- 只在 C# 相关文件类型下显示
  condition = {
    filetype = { "cs", "cshtml", "razor", "csproj" },
  },

  -- 缓存键使用 .sln 文件路径
  cache_key = function(opts)
    -- 使用 fd 命令查找
    if vim.fn.executable("fd") == 1 then
      local result = vim.system({ "fd", "-e", "sln", "-t", "f", "--max-depth", "5" }, {
        cwd = opts.dir,
        text = true,
      }):wait()
      if result.code == 0 and result.stdout then
        for line in result.stdout:gmatch("[^\r\n]+") do
          if line ~= "" then
            return vim.fs.joinpath(opts.dir, line)
          end
        end
      end
    end

    -- 回退到 vim.fs.find
    local found = vim.fs.find(function(name)
      return name:match("%.sln$")
    end, { path = opts.dir, limit = 1 })

    if #found > 0 then
      return found[1]
    end

    return nil
  end,
}

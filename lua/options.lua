require "nvchad.options"

-- add yours here!


if vim.fn.has('win32')==1 or vim.fn.has('win64')==1  then
  local powershell_options = {
    shell = vim.fn.executable "pwsh" == 1 and "pwsh" or "powershell",
    shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
    shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
    shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
    shellquote = "",
    shellxquote = "",
  }
  
  for option, value in pairs(powershell_options) do
    vim.opt[option] = value
  end
end

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
local opt = vim.opt
opt.number = true                -- 显示行号
opt.relativenumber = true        -- 相对行号
opt.tabstop = 4                  -- Tab宽度
opt.shiftwidth = 4               -- 缩进宽度
opt.expandtab = true             -- 将Tab转为空格
opt.smartindent = true           -- 智能缩进
opt.wrap = false                 -- 禁用自动换行
opt.swapfile = false             -- 禁用交换文件
opt.backup = false               -- 禁用备份文件
-- opt.undodir = os.getenv("HOME") .. "/.vim/undodir" -- 撤销文件目录
-- opt.undofile = true              -- 启用持久撤销


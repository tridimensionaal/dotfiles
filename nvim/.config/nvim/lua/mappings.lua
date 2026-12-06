vim.g.mapleader = " "

local map = vim.keymap.set

map("i", "jj", "<ESC>", { desc = "Exit insert mode" })

map({ "n", "x" }, "d", '"_d', { desc = "Delete without changing clipboard" })

--
map("n", "<leader>w", "<cmd>w<CR>", { desc = "save current buffer" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })

map("n", "<leader>h", "<C-w>h", { desc = "switch window left" })
map("n", "<leader>l", "<C-w>l", { desc = "switch window right" })
map("n", "<leader>k", "<C-w>k", { desc = "switch window up" })
map("n", "<leader>j", "<C-w>j", { desc = "switch window down" })

local function git_relative_path(path)
  -- Preserve literal environment variable names in file and directory names.
  path = vim.fs.abspath(path)
  for parent in vim.fs.parents(path) do
    if vim.uv.fs_stat(vim.fs.joinpath(parent, ".git")) then
      local prefix = vim.endswith(parent, "/") and parent or parent .. "/"
      return path:sub(#prefix + 1)
    end
  end
end

local function copy_file_path(relative_to_git)
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    vim.api.nvim_echo({ { "Current buffer has no file path", "WarningMsg" } }, true, {})
    return
  end

  if relative_to_git then
    path = git_relative_path(path)
    if not path then
      vim.api.nvim_echo({ { "Current file is outside a Git worktree", "WarningMsg" } }, true, {})
      return
    end
  end

  vim.fn.setreg("+", path, "v")
  vim.api.nvim_echo({ { path } }, true, {})
end

vim.api.nvim_create_user_command("FilePath", function()
  copy_file_path(false)
end, { desc = "Copy and show absolute file path" })

vim.api.nvim_create_user_command("GitFilePath", function()
  copy_file_path(true)
end, { desc = "Copy and show Git-relative file path" })

map("n", "<leader>pa", "<cmd>FilePath<CR>", { desc = "Copy and show absolute file path" })
map("n", "<leader>pg", "<cmd>GitFilePath<CR>", { desc = "Copy and show Git-relative file path" })

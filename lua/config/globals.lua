vim.filetype.add({ extension = { conf = "ini" } })

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.termguicolors = true
vim.o.clipboard = "unnamedplus"

-- Show in-progress command / partial keystrokes in the bottom-right
vim.o.showcmd = true

-- How long (ms) to wait for a mapped sequence to complete; also how long the
-- partial keystrokes stay visible in the bottom-right (default 1000)
vim.o.timeoutlen = 1000

-- Rounded borders for all native floating windows (LSP hover, diagnostics, etc.)
vim.o.winborder = "rounded"

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.textwidth = 0

-- Start with everything unfolded
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99

vim.o.scrolloff = 6

-- Set update time for gitsigns and vim-illuminate on cursor hold
vim.o.updatetime = 300

-- Separate sign column from gitsigns/diagnostics
vim.o.signcolumn = "yes"

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.undofile = true

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Restore the last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Set colorcolumn and textwidth for markdown files.
-- No 'linebreak': on 0.13-dev it makes any virt_lines below the last line
-- (precognition hints, obsidian footer) raise "E315: ml_get: Invalid lnum".
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.colorcolumn = "81"
    vim.opt_local.textwidth = 80
    vim.opt_local.conceallevel = 2
  end,
})

-- Set colorcolumn for Python files (black formatter uses 88-char line length)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.opt_local.colorcolumn = "88"
    vim.opt_local.formatoptions:remove("t")
  end,
})

-- Configure how diagnostics are shown
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- Overwrite files in place on save instead of rename-and-rewrite, so the file
-- never briefly disappears (obsidian.nvim's rg backlink search raced with it
-- on the NFS-mounted vault and failed with exit code 2)
vim.o.backupcopy = "yes"

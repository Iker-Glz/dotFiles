-- Neovim starter config: sensible defaults, no plugins (nothing to download).
-- Open a file:  nvim file.java      Save: :w      Quit: :q      Help: :Tutor
-- Want more (file tree, LSP, fuzzy finder)? Replace this folder with LazyVim:
--   https://www.lazyvim.org/installation

local opt = vim.opt

-- Look
opt.number = true            -- line numbers
opt.cursorline = true        -- highlight the current line
opt.termguicolors = true     -- full colors in kitty
opt.signcolumn = "yes"       -- keep the left column steady
opt.scrolloff = 8            -- keep 8 lines visible above/below the cursor
opt.wrap = false
vim.cmd.colorscheme("catppuccin")  -- comes with Neovim. Its background is the same as kitty's, so it's see-through

-- Editing
opt.mouse = "a"              -- click, select and scroll with the mouse
opt.clipboard = "unnamedplus" -- y / p use the normal clipboard (Ctrl+C / Ctrl+V elsewhere)
opt.expandtab = true         -- spaces, not tabs (like WPILib's Java style)
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true
opt.undofile = true          -- undo still works after closing and reopening a file

-- Searching
opt.ignorecase = true        -- /word finds Word too...
opt.smartcase = true         -- ...unless you type a capital letter
opt.splitright = true
opt.splitbelow = true

-- Keys (leader = Space)
vim.g.mapleader = " "
local map = vim.keymap.set
map({ "n", "i" }, "<C-s>", "<Cmd>w<CR><Esc>", { desc = "Save (Ctrl+S, like Windows)" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>e", "<Cmd>Explore<CR>", { desc = "File browser" })
map("n", "<leader>q", "<Cmd>q<CR>", { desc = "Quit" })

-- Briefly highlight what you copied (hl_op is new in Neovim 0.13; on_yank before that)
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() (vim.hl.hl_op or vim.hl.on_yank)() end,
})

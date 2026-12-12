-- Nix profiles and dev shells add XDG search paths even when they ship no Neovim files.
local missing_paths = {}
local function collect_missing(path)
    if not vim.uv.fs_stat(path) then
        missing_paths[#missing_paths + 1] = path
        missing_paths[#missing_paths + 1] = path .. "/after"
    end
end
for _, path in ipairs(vim.fn.stdpath("config_dirs")) do
    collect_missing(path)
end
for _, path in ipairs(vim.fn.stdpath("data_dirs")) do
    collect_missing(path .. "/site")
end
if #missing_paths > 0 then
    vim.opt.runtimepath:remove(missing_paths)
    vim.opt.packpath:remove(missing_paths)
end

vim.loader.enable()

vim.g.did_install_default_menus = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_getscript = 1
vim.g.loaded_getscriptPlugin = 1
vim.g.loaded_gzip = 1
vim.g.loaded_logiPat = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_node_provider = 0
vim.g.loaded_nvim_zip_plugin = 1
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_remote_plugins = 1
vim.g.loaded_rrhelper = 1
vim.g.loaded_ruby_provider = 0
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_vimball = 1
vim.g.loaded_vimballPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1

vim.o.clipboard = "unnamedplus"
vim.o.confirm = true -- Prompt to save instead of erroring on :q
vim.o.ignorecase = true
vim.o.inccommand = "split" -- Show live preview of substitutions
vim.o.laststatus = 3
vim.o.list = true
vim.o.nrformats = "unsigned"
vim.o.number = true
vim.o.scrolloff = 8 -- Keep context around the cursor
vim.o.shortmess = vim.o.shortmess .. "astWAIcqS" -- Shorten all messages
vim.o.signcolumn = "yes"
vim.o.smartcase = true -- Case-sensitive only when the pattern has a capital
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.undofile = true -- Persist undo history across sessions
vim.o.updatetime = 250 -- Faster CursorHold for LSP hover/diagnostics (default: 4000)
vim.o.completeopt = "menu,menuone,noselect"

-- Handling of whitespace
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2

-- Map <leader> to space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Move visually selected blocks to move up/down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Keep cursor where it is when joining lines
vim.keymap.set("n", "J", "mzJ`z")

vim.api.nvim_create_user_command("Remove", function()
    local path = vim.fn.expand("%")
    vim.fn.delete(path)
    vim.cmd("bdelete!")
end, {})

vim.api.nvim_create_user_command("Rename", function(o)
    local old = vim.fn.expand("%:p")
    local new = vim.fn.fnamemodify(old, ":h") .. "/" .. o.args
    vim.fn.rename(old, new)
    vim.cmd("edit " .. new)
    vim.cmd("bdelete! #")
end, { nargs = 1, complete = "file" })

-- Source directly to avoid a runtimepath lookup during startup.
dofile(vim.fs.joinpath(vim.fn.stdpath("config"), "colors", "ayu.lua"))

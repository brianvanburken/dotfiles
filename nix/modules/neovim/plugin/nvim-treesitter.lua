-- Parsers are installed by Nix (nix/modules/neovim.nix); language.add()
-- fails for languages without one, such as fff_input.
local is_plugin_loaded = false
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang or not vim.treesitter.language.add(lang) then return end

        if not is_plugin_loaded then
            vim.cmd.packadd("nvim-treesitter")
            is_plugin_loaded = true
        end
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        -- Built-in ftplugins (help, lua, markdown, query) already start
        -- treesitter, and starting again stacks a second highlighter on the
        -- same parser without destroying the first:
        -- https://github.com/neovim/neovim/blob/v0.12.4/runtime/ftplugin/lua.lua#L2
        -- https://github.com/neovim/neovim/blob/v0.12.4/runtime/lua/vim/treesitter/highlighter.lua#L92
        if not vim.treesitter.highlighter.active[args.buf] then
            vim.treesitter.start(args.buf, lang)
        end
    end,
})

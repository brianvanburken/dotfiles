return {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    -- Files under the same directory containing one of these markers share
    -- one LSP server connection.
    root_markers = {
        '.luarc.json',
        '.luarc.jsonc',
        '.stylua.toml'
    },
    settings = {
        Lua = {
            completion = {
                enable = true,
                showWord = "Disable",
            },
            runtime = {
                -- LuaJIT in the case of Neovim
                version = "LuaJIT",
            },
            workspace = {
                -- Make the server aware of Neovim runtime files
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
            },
            -- Do not send telemetry data containing a randomized but unique identifier
            telemetry = {
                enable = false,
            },
        },
    },
}

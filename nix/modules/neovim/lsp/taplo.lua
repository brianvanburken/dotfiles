return {
    cmd = { "taplo", "lsp", "stdio" },
    cmd_env = { RUST_LOG = "error" },
    filetypes = {
        "toml",
    },
    -- Leave formatting to oxfmt. Taplo has no setting to turn it off.
    on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
    end,
}

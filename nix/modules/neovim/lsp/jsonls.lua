return {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = {
        "json",
        "jsonc",
    },
    init_options = {
        -- Leave formatting to oxfmt.
        provideFormatter = false,
    },
}

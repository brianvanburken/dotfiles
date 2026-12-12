return {
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = {
        "yaml",
    },
    settings = {
        yaml = {
            -- Leave formatting to oxfmt.
            format = { enable = false },
        },
    },
}

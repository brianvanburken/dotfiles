local lsp_path = vim.fs.joinpath(vim.fn.stdpath("config"), "lsp")

-- Servers come from the project environment (direnv), so only enable those installed.
local function is_installed(name)
    local cmd = vim.lsp.config[name].cmd
    return type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1
end

local function installed_lsps()
    local lsps = {}
    for fname, _ in vim.fs.dir(lsp_path) do
        local name = fname:match("^([^/]+)%.lua$")
        if name and is_installed(name) then
            lsps[#lsps + 1] = name
        end
    end
    return lsps
end

vim.api.nvim_create_autocmd("CursorHold", {
    group = vim.api.nvim_create_augroup("UserDiagnostics", { clear = true }),
    callback = function()
        vim.diagnostic.open_float(nil, { focus = false, scope = "cursor" })
    end,
})

-- Defer LSP setup until after the first file is displayed. vim.lsp.enable()
-- revisits buffers whose FileType event has already fired.
vim.api.nvim_create_autocmd("FileType", {
    once = true,
    callback = function()
        vim.schedule(function()
            vim.diagnostic.config({
                float = {
                    border = "rounded",
                    source = "if_many",
                },
            })
            vim.lsp.codelens.enable()
            vim.lsp.inlay_hint.enable()
            vim.lsp.on_type_formatting.enable()
            vim.lsp.inline_completion.enable()
            vim.lsp.enable(installed_lsps())
        end)
    end,
})

-- Apply first autocomplete item if omnifunc is open, else indent as normal
vim.keymap.set("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return vim.api.nvim_replace_termcodes("<C-n><C-y>", true, true, true)
    else
        return vim.api.nvim_replace_termcodes("<Tab>", true, true, true)
    end
end, { expr = true, silent = true })

-- Only oxfmt formats its file types, even when it is not installed.
-- Servers supporting "textDocument/willSaveWaitUntil" already format on save
-- through Neovim, so skip those.
local function save_formatter(bufnr)
    local is_oxfmt_filetype = vim.tbl_contains(vim.lsp.config.oxfmt.filetypes, vim.bo[bufnr].filetype)
    local formatters = vim.lsp.get_clients({
        bufnr = bufnr,
        name = is_oxfmt_filetype and "oxfmt" or nil,
        method = "textDocument/formatting",
    })
    return vim.iter(formatters):find(function(client)
        return not client:supports_method("textDocument/willSaveWaitUntil")
    end)
end

vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("UserLspFormat", { clear = true }),
    callback = function(args)
        local formatter = save_formatter(args.buf)
        if formatter then
            vim.lsp.buf.format({ bufnr = args.buf, id = formatter.id, timeout_ms = 1000 })
        end
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        end

        if client:supports_method("textDocument/inlineCompletion") then
            vim.keymap.set("i", "<D-y>", function()
                if not vim.lsp.inline_completion.get() then
                    return "<D-y>"
                end
            end, { expr = true, replace_keycodes = true, buffer = args.buf, desc = "Accept inline completion" })

            vim.keymap.set("i", "<D-j>", function()
                vim.lsp.inline_completion.select({ count = 1 })
            end, { buffer = args.buf, desc = "Next inline completion" })

            vim.keymap.set("i", "<D-k>", function()
                vim.lsp.inline_completion.select({ count = -1 })
            end, { buffer = args.buf, desc = "Previous inline completion" })
        end

        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, noremap = true, silent = true })
    end,
})

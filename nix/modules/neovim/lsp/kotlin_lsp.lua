return {
    cmd = { "intellij-server", "--stdio" },
    filetypes = {
        "kotlin",
    },
    -- Settings files first, so a module's build file doesn't split a multi-project build
    root_markers = {
        "settings.gradle.kts",
        "settings.gradle",
        "build.gradle.kts",
        "build.gradle",
        "pom.xml",
    },
    -- Needs a project to import, a lone .kt file has none
    workspace_required = true,
}

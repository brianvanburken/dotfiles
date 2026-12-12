function load_direnv
    test -f .envrc; or test -f ../.envrc
    or return

    source "$__fish_config_dir/direnv-hook.fish"
    or return

    functions -e __load_direnv_on_cd __load_direnv_on_first_command load_direnv
    __direnv_export_eval
end

function __load_direnv_on_cd --on-variable PWD
    load_direnv
end

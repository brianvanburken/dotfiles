function z --wraps __zoxide_z
    if not functions -q __zoxide_z
        source "$__fish_config_dir/zoxide-init.fish"
    end
    __zoxide_z $argv
end

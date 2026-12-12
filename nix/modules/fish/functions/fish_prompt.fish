function fish_prompt
    # Must be captured before any command below overwrites it
    set -l last_status $status

    # Call the builtins directly to skip function autoload lookups on the first prompt.
    builtin set_color --bold
    builtin printf %s "$(builtin path basename -- "$PWD")"

    if test $last_status -ne 0
        builtin set_color --bold red
    else
        builtin set_color normal
    end

    builtin printf ' $ '

    builtin set_color normal
end

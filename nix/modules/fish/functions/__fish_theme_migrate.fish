# Startup optimisation: shadows fish's built-in __fish_theme_migrate.
#
# Fish's embedded config.fish calls it in every interactive shell. It only migrates
# when the universal __fish_initialized is set, which never happens here because
# fish_variables is baked read-only by nix/modules/fish.nix. Without this file, fish
# searches every directory in fish_function_path before loading its embedded copy.
#
# Depends on fish internals: if a fish release gives it other work, that work is skipped.
function __fish_theme_migrate
end

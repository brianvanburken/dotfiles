{
  # macOS's path_helper puts the system directories in front of Nix's.
  # Sets PATH directly: fish_add_path and fish_user_paths each cost ~0.5 ms of startup.
  # CARGO_HOME is a universal variable from nix/home/fish-variables.fish.
  programs.fish.shellInit = ''
    set -gx PATH $CARGO_HOME/bin /run/current-system/sw/bin (string match -v -- $CARGO_HOME/bin (string match -v -- /run/current-system/sw/bin $PATH))
  '';
}

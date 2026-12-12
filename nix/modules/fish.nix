{
  isDarwin,
  lib,
  pkgs,
  user,
  ...
}:

lib.mkMerge [
  {
    programs.fish = {
      enable = true;
      useBabelfish = true;
    };
    environment.shells = [ pkgs.fish ];
    # Used by the abbreviations and functions in ./fish
    environment.systemPackages = with pkgs; [
      eza
      zoxide
    ];

    home-manager.users.${user.name} =
      { config, ... }:
      let
        # Read-only, so `set -U` fails loudly; change ./fish-variables.fish instead.
        # The interactive run first lets fish record its migration version.
        fishVariables = pkgs.runCommand "fish_variables" { nativeBuildInputs = [ pkgs.fish ]; } ''
          # No exported XDG_* variables, they would shadow the universal ones
          export HOME="$TMPDIR/home"
          fish --interactive --command exit
          fish ${./fish-variables.fish} ${lib.escapeShellArg config.home.homeDirectory}
          cp "$HOME/.config/fish/fish_variables" "$out"
        '';
      in
      {
        xdg.configFile = {
          fish = {
            source = ./fish;
            recursive = true;
          };
          "fish/fish_variables".source = fishVariables;
        };
      };
  }
  (
    if isDarwin then
      {
        # macOS's path_helper puts the system directories in front of Nix's.
        # Sets PATH directly: fish_add_path and fish_user_paths each cost ~0.5 ms of startup.
        # CARGO_HOME is a universal variable from ./fish-variables.fish.
        programs.fish.shellInit = ''
          set -gx PATH $CARGO_HOME/bin /run/current-system/sw/bin (string match -v -- $CARGO_HOME/bin (string match -v -- /run/current-system/sw/bin $PATH))
        '';
      }
    else
      { users.users.${user.name}.shell = pkgs.fish; }
  )
]

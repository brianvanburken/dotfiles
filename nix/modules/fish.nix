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
      shellAbbrs = {
        e = "nvim";

        g = "git";
        ga = "git add";
        gam = "git commit --amend";
        gap = "git add --patch";
        gcm = "git commit -m";
        gl = "git log";
        gp = "git push";
        gpf = "git push --force-with-lease";
        gpl = "git pull --rebase";
        gs = "git switch";
        gsc = "git switch -c";
        gsm = "git switch main 2>/dev/null || git switch master";
        gws = "git status";

        l = "eza --group-directories-first -lahg --no-user";
        t = "eza -T -L 3";
        mkdir = "mkdir -p";
        "..." = "cd ../../";
        mine = "sudo chown -R $(whoami):admin";
      };
    };
    environment.shells = [ pkgs.fish ];
    # Used by the abbreviations above and the functions in ./fish
    environment.systemPackages = with pkgs; [
      eza
      zoxide
    ];

    home-manager.users.${user.name} =
      { config, ... }:
      let
        # Read-only, so `set -U` fails loudly; change ./fish-variables.fish instead.
        fishVariables = pkgs.runCommand "fish_variables" { nativeBuildInputs = [ pkgs.fish ]; } ''
          # No exported XDG_* variables, they would shadow the universal ones
          export HOME="$TMPDIR/home"
          fish ${./fish-variables.fish} ${lib.escapeShellArg config.home.homeDirectory}
          cp "$HOME/.config/fish/fish_variables" "$out"
        '';
        zoxideExe = lib.getExe pkgs.zoxide;
        zoxideInit = pkgs.runCommand "zoxide-init.fish" { } ''
          ${zoxideExe} init fish --no-cmd > "$out"
        '';
        # The hook calls direnv by its store path, so unlike zoxide it needs no runtime check.
        direnvHook = pkgs.runCommand "direnv-hook.fish" { } ''
          ${lib.getExe config.programs.direnv.package} hook fish > "$out"
        '';
      in
      {
        xdg.configFile = {
          fish = {
            source = ./fish;
            recursive = true;
          };
          "fish/fish_variables".source = fishVariables;
          "fish/direnv-hook.fish".source = direnvHook;
          "fish/zoxide-init.fish".text = ''
            # zoxide reads these options at init time. A Fish function can override the init command itself.
            # -ef follows profile symlinks, so a separate binary earlier on PATH (e.g. in $CARGO_HOME/bin) generates its own hook.
            if set -q _ZO_ECHO; or set -q _ZO_RESOLVE_SYMLINKS
              or functions -q zoxide
              or not test "$(command -s zoxide)" -ef ${zoxideExe}
              zoxide init fish --no-cmd | source
            else
              source ${zoxideInit}
            end
          '';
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
          set -l cargo_bin $CARGO_HOME/bin
          set -l system_bin /run/current-system/sw/bin
          # Child shells usually inherit these entries in the right positions already.
          if test "$PATH[1..2]" != "$cargo_bin:$system_bin"
            or contains -- "$cargo_bin" $PATH[3..]
            or contains -- "$system_bin" $PATH[3..]
            set -gx PATH $cargo_bin $system_bin (string match -v -- "$cargo_bin" (string match -v -- "$system_bin" $PATH))
          end
        '';
      }
    else
      { users.users.${user.name}.shell = pkgs.fish; }
  )
]

{ config, user, ... }:

{
  home-manager.users.${user.name}.imports = [ ../home/codex.nix ];
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CODEX_HOME =
    config.home-manager.users.${user.name}.home.sessionVariables.CODEX_HOME;
}

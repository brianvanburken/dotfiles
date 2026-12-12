{ config, user, ... }:

{
  home-manager.users.${user.name}.programs.codex.enable = true;
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CODEX_HOME =
    config.home-manager.users.${user.name}.home.sessionVariables.CODEX_HOME;
}

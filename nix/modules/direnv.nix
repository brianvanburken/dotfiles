{ user, ... }:

{
  # Hooked into fish lazily by ./fish/functions/load_direnv.fish
  home-manager.users.${user.name}.programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = false;
    config.global.hide_env_diff = true;
    stdlib = ''
      NIX_DIRENV_SKIP_VERSION_CHECK=1
      log_status() { :; }
      _nix_direnv_warning() { log_error "nix-direnv: $*"; }
    '';
  };
}

{ pkgs, user, ... }:

{
  environment.systemPackages = [ pkgs.gitleaks ];

  # Found through GITLEAKS_CONFIG from ./fish-variables.fish
  home-manager.users.${user.name}.xdg.configFile."gitleaks/config.toml".source =
    (pkgs.formats.toml { }).generate "gitleaks-config.toml"
      {
        extend.useDefault = true;
      };
}

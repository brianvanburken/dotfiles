{ pkgs, ... }:

{
  # Found through GITLEAKS_CONFIG from nix/home/fish-variables.fish
  xdg.configFile."gitleaks/config.toml".source =
    (pkgs.formats.toml { }).generate "gitleaks-config.toml"
      {
        extend.useDefault = true;
      };
}

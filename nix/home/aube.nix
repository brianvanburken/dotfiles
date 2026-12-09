{ pkgs, ... }:

{
  xdg.configFile."aube/config.toml".source = (pkgs.formats.toml { }).generate "aube-config.toml" {
    paranoid = true;
    defaultLockfileFormat = "pnpm";
  };
}

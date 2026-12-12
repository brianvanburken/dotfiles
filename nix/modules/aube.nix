{ pkgs, user, ... }:

{
  home-manager.users.${user.name}.xdg.configFile."aube/config.toml".source =
    (pkgs.formats.toml { }).generate "aube-config.toml"
      {
        paranoid = true;
        defaultLockfileFormat = "pnpm";
      };
}

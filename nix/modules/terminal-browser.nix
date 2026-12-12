{
  isDarwin,
  lib,
  pkgs,
  user,
  ...
}:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "terminal-browser" ];

  # Read-only: changes made from inside terminal-browser are lost on the next switch
  home-manager.users.${user.name}.xdg.configFile."terminal-browser/settings.json".source =
    (pkgs.formats.json { }).generate "settings.json"
      {
        "search.engine" = "https://www.ecosia.org/search?q=%s";
        "search.suggestions" = "off";
        "telemetry.usage" = "off";
        "telemetry.crashReports" = "off";
        "updates.check" = "off";
      };
}

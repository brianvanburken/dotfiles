{ pkgs, ... }:

{
  # Read-only: changes made from inside terminal-browser are lost on the next switch
  xdg.configFile."terminal-browser/settings.json".source =
    (pkgs.formats.json { }).generate "settings.json"
      {
        "search.engine" = "https://www.google.com/search?q=%s&udm=14";
        "search.suggestions" = "off";
        "telemetry.usage" = "off";
        "telemetry.crashReports" = "off";
        "updates.check" = "off";
      };
}

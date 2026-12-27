{
  isDarwin,
  lib,
  pkgs,
  user,
  ...
}:

lib.mkMerge [
  (
    if isDarwin then
      { homebrew.casks = [ "ghostty" ]; }
    else
      { environment.systemPackages = [ pkgs.ghostty ]; }
  )
  {
    home-manager.users.${user.name}.programs.ghostty = {
      enable = true;
      # Installed above
      package = null;
      # Needs the package
      systemd.enable = false;

      settings = {
        clipboard-trim-trailing-spaces = true;

        cursor-style = "block";
        cursor-style-blink = false;
        shell-integration = "fish";
        shell-integration-features = "no-cursor";

        font-family = "JetBrains Mono";
        font-size = 13;
        font-thicken = true;
        font-thicken-strength = 100;
        font-feature = "-calt";

        theme = "dark:Ayu,light:Ayu Light";
        unfocused-split-opacity = "0.6";
        window-theme = "system";
        mouse-hide-while-typing = true;
        selection-invert-fg-bg = true;

        keybind = [
          "unconsumed:ctrl+h=goto_split:left"
          "unconsumed:ctrl+j=goto_split:bottom"
          "unconsumed:ctrl+k=goto_split:top"
          "unconsumed:ctrl+l=goto_split:right"

          "ctrl+b>h=new_split:left"
          "ctrl+b>j=new_split:down"
          "ctrl+b>k=new_split:up"
          "ctrl+b>l=new_split:right"
        ];

        window-save-state = "always";
        quit-after-last-window-closed = true;
        confirm-close-surface = false;
      }
      // (
        if isDarwin then
          {
            macos-titlebar-style = "tabs";
            macos-titlebar-proxy-icon = "hidden";
          }
        else
          {
            # KDE defaults to its own titlebar, which hides the GTK one
            window-decoration = "client";
            gtk-titlebar-style = "tabs";
          }
      );
    };
  }
]

{ pkgs, ... }:

{
  programs.alacritty = {
    # macOS uses ghostty.nix
    enable = pkgs.stdenv.hostPlatform.isLinux;
    # Alacritty can't follow the system's light/dark switch like Ghostty does
    theme = "ayu_dark";

    settings = {
      font.size = 13;
      mouse.hide_when_typing = true;
      # Like selection-invert-fg-bg in Ghostty
      colors.selection = {
        text = "CellBackground";
        background = "CellForeground";
      };
    };
  };
}

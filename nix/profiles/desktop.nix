# Apps for any desktop; Mac-only ones do nothing on NixOS
{
  imports = [
    ../modules/firefox.nix
    ../modules/flux.nix
    ../modules/iina.nix
    ../modules/keka.nix
    ../modules/libreoffice.nix
    ../modules/obsidian.nix
    ../modules/spotify.nix
    ../modules/terminal-browser.nix
    ../modules/tinycast.nix
  ];
}

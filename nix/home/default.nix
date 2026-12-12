{ config, lib, ... }:

let
  repository = ../..;
  checkout = "${config.home.homeDirectory}/Developer/personal/dotfiles";

  # Links to the same path in the checkout, where apps can write, unlike the store
  mkCheckoutSymlink =
    path:
    assert lib.assertMsg (builtins.pathExists path) "${toString path} is missing or not added to git";
    config.lib.file.mkOutOfStoreSymlink "${checkout}/${lib.removePrefix "./" (lib.path.removePrefix repository path)}";
in
{
  imports = [
    ./aube.nix
    ./direnv.nix
    ./fish.nix
    ./ghostty.nix
    ./git.nix
    ./gitleaks.nix
    ./neovim.nix
    ./ripgrep.nix
    ./ssh.nix
    ./yt-dlp.nix
  ];

  home.stateVersion = "26.11";

  lib.dotfiles = { inherit mkCheckoutSymlink; };

  xdg.enable = true;
  home.preferXdgDirectories = true;
}

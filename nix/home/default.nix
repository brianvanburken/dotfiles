{ config, lib, ... }:

let
  repository = ../..;
  checkout = "${config.home.homeDirectory}/Developer/personal/dotfiles";

  # Links to the same path in the checkout, where apps can write, unlike the store
  mkCheckoutSymlink =
    path:
    assert lib.assertMsg (builtins.pathExists path) "${toString path} is missing or not added to git";
    config.lib.file.mkOutOfStoreSymlink "${checkout}/${lib.removePrefix "./" (lib.path.removePrefix repository path)}";

  # Links each directory in configDirectory into ~/.config. Apps that write to their
  # own config link to the checkout instead of the read-only store.
  linkConfigDirectories =
    {
      configDirectory,
      appWrittenDirectories ? [ ],
    }:
    lib.mapAttrs (
      name: _:
      let
        path = configDirectory + "/${name}";
      in
      if lib.elem name appWrittenDirectories then
        { source = mkCheckoutSymlink path; }
      else
        {
          source = path;
          recursive = true;
        }
    ) (lib.filterAttrs (_: type: type == "directory") (builtins.readDir configDirectory));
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

  lib.dotfiles = { inherit mkCheckoutSymlink linkConfigDirectories; };

  xdg.enable = true;
  xdg.configFile = linkConfigDirectories { configDirectory = repository + "/config/shared"; };
}

{
  config,
  lib,
  pkgs,
  ...
}:

let
  repository = ../..;
  checkout = "${config.home.homeDirectory}/Developer/personal/dotfiles";
  dotfiles = repository + "/config";
  directories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir dotfiles);
  # These apps write to their own config, so they link to the checkout instead of the read-only store
  appWrittenDirectories = [ "tinycast" ];

  # Links to the same path in the checkout, where apps can write, unlike the store
  mkCheckoutSymlink =
    path:
    assert lib.assertMsg (builtins.pathExists path) "${toString path} is missing or not added to git";
    config.lib.file.mkOutOfStoreSymlink "${checkout}/${lib.removePrefix "./" (lib.path.removePrefix repository path)}";

  linkFromStore = name: {
    source = dotfiles + "/${name}";
    recursive = true;
  };
  linkFromCheckout = name: {
    source = mkCheckoutSymlink (dotfiles + "/${name}");
  };
in
{
  imports = [
    ./direnv.nix
    ./fish.nix
    ./git.nix
    ./neovim.nix
    ./ssh.nix
    ./terminal-browser.nix
  ];

  home.stateVersion = "26.11";

  lib.dotfiles = { inherit mkCheckoutSymlink; };

  targets.darwin = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    copyApps.enable = false;
    currentHostDefaults."com.apple.screensaver".idleTime = 300;
  };

  xdg.enable = true;
  xdg.configFile = lib.mapAttrs (
    name: _: if lib.elem name appWrittenDirectories then linkFromCheckout name else linkFromStore name
  ) directories;
}

{ pkgs, ... }:

{
  imports = [
    ../../system/nixos
    ../../system/nixos/niri.nix
    ../../modules/alacritty.nix
    ../../modules/claude.nix
    ../../modules/cli-tools.nix
    ../../modules/codex.nix
    ../../modules/direnv.nix
    ../../modules/firefox.nix
    ../../modules/fish.nix
    ../../modules/git.nix
    ../../modules/gitleaks.nix
    ../../modules/neovim.nix
    ../../modules/ripgrep.nix
    ../../modules/ssh.nix
    ../../modules/vimhjkl.nix
    # Written by setup/install-nixos.sh
    ./hardware-configuration.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

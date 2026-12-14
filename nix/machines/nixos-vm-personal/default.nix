{ pkgs, ... }:

{
  imports = [
    ../../system/nixos
    ../../system/nixos/niri.nix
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

  # Ghostty isn't used here: it needs OpenGL 4.3, more than the VM's GPU offers.
  # foot draws on the CPU; open it from fuzzel.
  environment.systemPackages = [ pkgs.foot ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

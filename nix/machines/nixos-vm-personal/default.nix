{ pkgs, ... }:

{
  imports = [
    ../../nixos
    ../../nixos/niri.nix
    ../../nixos/personal.nix
    # Written by setup/install-nixos.sh
    ./hardware-configuration.nix
  ];

  # Ghostty may not start here: it needs OpenGL 4.3, more than the VM's GPU offers.
  # foot draws on the CPU; open it from fuzzel.
  environment.systemPackages = [ pkgs.foot ];

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

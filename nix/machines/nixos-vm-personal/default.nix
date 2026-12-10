{
  imports = [
    ../../nixos
    ../../nixos/niri.nix
    ../../nixos/personal.nix
    # Written by setup/install-nixos.sh
    ./hardware-configuration.nix
  ];

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

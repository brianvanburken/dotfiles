{
  imports = [
    ../../nixos
    ../../modules/plasma.nix
    ../../profiles/desktop.nix
    ../../profiles/developer.nix
    ../../profiles/personal.nix
    # Written by setup/install-nixos.sh
    ./hardware-configuration.nix
  ];

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

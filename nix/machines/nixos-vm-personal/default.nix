{
  imports = [
    ../../nixos
    ../../nixos/plasma.nix
    ../../nixos/personal.nix
    # Generated in the VM by `nixos-generate-config --show-hardware-config`
    ./hardware-configuration.nix
  ];

  # Must match the release the VM was installed with
  system.stateVersion = "26.11";
}

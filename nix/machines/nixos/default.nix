{ pkgs, user, ... }:

{
  imports = [
    ../../common
    # Generated in the VM by `nixos-generate-config --show-hardware-config`
    ./hardware-configuration.nix
  ];

  # Must match the release the VM was installed with
  system.stateVersion = "26.11";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Keeps activation from creating ~/.nix-profile and ~/.nix-defexpr, as on macOS
    use-xdg-base-directories = true;
  };

  # Git signs with the agent's first key
  programs.ssh.startAgent = true;

  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Amsterdam";

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };
}

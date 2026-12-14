{ inputs, user, ... }:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ../shared
  ];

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
  # Old generations keep their packages on disk until collected
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  # Electron apps and Spotify skip XWayland, so text stays sharp when scaled
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Amsterdam";

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };
}

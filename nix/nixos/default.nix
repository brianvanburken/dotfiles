{
  lib,
  pkgs,
  user,
  ...
}:

{
  imports = [
    ../shared
    ./firefox.nix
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
  # Each old generation keeps a full copy of Plasma on disk
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  # Electron apps and Spotify skip XWayland, so text stays sharp when scaled
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Amsterdam";

  # Some apps only exist for x86_64-linux, so other platforms skip them
  environment.systemPackages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) (
    with pkgs;
    [
      # Configured by nix/home/ghostty.nix, like on macOS
      ghostty
      # Qt build so it matches Plasma's theme and file dialogs
      libreoffice-qt
      spotify
    ]
  );

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };
}

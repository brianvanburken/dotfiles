{
  config,
  lib,
  pkgs,
  user,
  ...
}:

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
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    kate
    khelpcenter
    konsole
    krdp
    okular
    plasma-keyboard
    qrca
  ];
  # Kontact, Merkuro, KMail and Akonadi; Proton Mail handles mail
  programs.kde-pim.enable = false;

  # Replaces Konsole, and reads config/ghostty like on macOS
  environment.systemPackages = [ pkgs.ghostty ];

  programs.firefox = {
    enable = true;
    policies = import ../../common/firefox-policies.nix {
      inherit lib;
      homeDirectory = config.users.users.${user.name}.home;
      extraExtensionInstallUrls = { };
    };
  };

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };
}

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

  environment.systemPackages = with pkgs; [
    calibre
    # Replaces Konsole, and reads config/ghostty like on macOS
    ghostty
    gridcraft
    obsidian
    (callPackage ./openexpress.nix { })
    proton-vpn
    signal-desktop
    wordcraft
  ];
  # openExpress reaches Garmin watches over MTP
  services.gvfs.enable = true;

  home-manager.users.${user.name}.imports = [ ../../home/claude.nix ];
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CLAUDE_CONFIG_DIR =
    config.home-manager.users.${user.name}.programs.claude-code.configDir;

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

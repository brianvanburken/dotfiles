{ pkgs, user, ... }:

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

  # Git signs with the agent's first key
  programs.ssh.startAgent = true;

  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Amsterdam";

  environment.systemPackages = with pkgs; [
    # Reads config/shared/ghostty like on macOS
    ghostty
    gridcraft
    obsidian
    wordcraft
  ];

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.fish;
  };
}

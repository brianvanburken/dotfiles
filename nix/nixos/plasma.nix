{ pkgs, ... }:

{
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    # Can't manage Nix packages; installed only because Plasma enables fwupd
    discover
    elisa
    kate
    khelpcenter
    # Ghostty replaces it
    konsole
    krdp
    okular
    plasma-keyboard
    plasma-workspace-wallpapers
    qrca
    union
  ];
  # Kontact, Merkuro, KMail and Akonadi; Proton Mail handles mail
  programs.kde-pim.enable = false;
  services.orca.enable = false;

  # Media controls and notifications; Plasma installs its native messaging host
  firefox.extraExtensions."plasma-browser-integration@kde.org" = {
    slug = "plasma-integration";
    allowInPrivate = true;
  };
}

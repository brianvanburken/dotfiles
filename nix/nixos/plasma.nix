{ pkgs, ... }:

{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    kate
    khelpcenter
    # Ghostty replaces it
    konsole
    krdp
    okular
    plasma-keyboard
    qrca
  ];
  # Kontact, Merkuro, KMail and Akonadi; Proton Mail handles mail
  programs.kde-pim.enable = false;

  # Media controls and notifications; Plasma installs its native messaging host
  firefox.extraExtensions."plasma-browser-integration@kde.org" = {
    slug = "plasma-integration";
    allowInPrivate = true;
  };
}

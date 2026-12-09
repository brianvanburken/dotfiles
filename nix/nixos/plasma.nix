{ pkgs, user, ... }:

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

  # Like Cmd-Space for Tinycast on macOS; Plasma picks it up at the next login
  home-manager.users.${user.name} =
    { lib, ... }:
    {
      home.activation.openKrunnerWithSuperSpace = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${lib.getExe' pkgs.kdePackages.kconfig "kwriteconfig6"} --file kglobalshortcutsrc \
          --group services --group org.kde.krunner.desktop \
          --key _launch $'Meta+Space\tAlt+Space\tAlt+F2\tSearch'
      '';
    };

  # Media controls and notifications; Plasma installs its native messaging host
  firefox.extraExtensions."plasma-browser-integration@kde.org" = {
    slug = "plasma-integration";
    allowInPrivate = true;
  };
}

{
  lib,
  options,
  pkgs,
  user,
  ...
}:

lib.mkMerge [
  {
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;
    # No installed app uses Qt 5; one added later would lose the Breeze look
    services.desktopManager.plasma6.enableQt5Integration = false;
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
    # Night Light and light/dark switching use the fixed location set below
    services.geoclue2.enable = false;

    # Electron apps and Spotify skip XWayland, so text stays sharp when scaled
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # Plasma picks these up at the next login
    home-manager.users.${user.name} =
      { lib, ... }:
      let
        kwriteconfig6 = lib.getExe' pkgs.kdePackages.kconfig "kwriteconfig6";
      in
      {
        # Like Cmd-Space for Tinycast on macOS
        home.activation.openKrunnerWithSuperSpace = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${kwriteconfig6} --file kglobalshortcutsrc \
            --group services --group org.kde.krunner.desktop \
            --key _launch $'Meta+Space\tAlt+Space\tAlt+F2\tSearch'
        '';
        # Windows and menus open instantly, and slow GPUs draw fewer frames
        home.activation.disableAnimations = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${kwriteconfig6} --file kdeglobals --group KDE --key AnimationDurationFactor 0
        '';
        # Saves memory and disk I/O; KRunner still finds apps, but no longer files
        home.activation.disableFileIndexing = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${kwriteconfig6} --file baloofilerc --group "Basic Settings" --key Indexing-Enabled false
        '';
        # Warmer screen colors from sunset to sunrise
        home.activation.enableNightLight = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${kwriteconfig6} --file kwinrc --group NightColor --key Active true
        '';
        # Amsterdam, for the sunset and sunrise times of Night Light and light/dark switching
        home.activation.setFixedLocation = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${kwriteconfig6} --file knighttimerc --group Location --key Automatic false
          run ${kwriteconfig6} --file knighttimerc --group Location --key Latitude 52.37
          run ${kwriteconfig6} --file knighttimerc --group Location --key Longitude 4.90
        '';
      };
  }
  # Media controls and notifications; Plasma installs its native messaging host.
  # Only on machines with ./firefox.nix.
  (lib.optionalAttrs (options ? firefox) {
    firefox.extraExtensions."plasma-browser-integration@kde.org" = {
      slug = "plasma-integration";
      allowInPrivate = true;
    };
  })
]

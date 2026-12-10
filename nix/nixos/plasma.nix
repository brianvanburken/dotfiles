{
  inputs,
  pkgs,
  user,
  ...
}:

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
  home-manager.users.${user.name} = {
    imports = [ inputs.plasma-manager.homeModules.plasma-manager ];
    programs.plasma = {
      enable = true;
      # Like Cmd-Space for Tinycast on macOS
      krunner.shortcuts.launch = [
        "Meta+Space"
        "Alt+Space"
        "Alt+F2"
        "Search"
      ];
      configFile = {
        # Windows and menus open instantly, and slow GPUs draw fewer frames
        kdeglobals.KDE.AnimationDurationFactor = 0;
        # Saves memory and disk I/O; KRunner still finds apps, but no longer files
        baloofilerc."Basic Settings"."Indexing-Enabled" = false;
        # Warmer screen colors from sunset to sunrise. Not kwin.nightLight, which
        # would also remove the other Night Light settings.
        kwinrc.NightColor.Active = true;
        # Amsterdam, for the sunset and sunrise times of Night Light and light/dark switching
        knighttimerc.Location = {
          Automatic = false;
          Latitude = 52.37;
          Longitude = 4.90;
        };
      };
    };
  };

  # Media controls and notifications; Plasma installs its native messaging host
  firefox.extraExtensions."plasma-browser-integration@kde.org" = {
    slug = "plasma-integration";
    allowInPrivate = true;
  };
}

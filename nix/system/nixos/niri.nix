{
  lib,
  pkgs,
  user,
  ...
}:
let
  lockScreen = "${pkgs.swaylock}/bin/swaylock -f";
in
{
  programs.niri.enable = true;
  xdg.portal = {
    config.niri.default = lib.mkForce [ "gtk" ];
    extraPortals = lib.mkForce [ pkgs.xdg-desktop-portal-gtk ];
  };
  security.pam.services.swaylock = { };

  # Lists the keys in ~/.ssh, so git signs with the first; it offers to keep the
  # passphrase in the keyring that login unlocks, so no ssh-add after each boot
  services.gnome.gcr-ssh-agent.enable = true;
  programs.ssh.startAgent = false;

  # A login screen starts niri, so fish needs no login hook. Such a hook loops,
  # because niri-session restarts itself through a fish login shell.
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${lib.getExe' pkgs.tuigreet "tuigreet"} --cmd niri-session";
  };

  services.pipewire = {
    enable = true;
    # The X11 bell starts XWayland at login even when no X11 apps are open.
    extraConfig.pipewire."90-disable-x11-bell" = {
      "context.properties"."module.x11.bell" = false;
    };
  };

  environment.systemPackages = with pkgs; [
    # niri starts it when an X11 app opens
    xwayland-satellite
    # Used by the brightness and media keys in niri.kdl
    brightnessctl
    playerctl
  ];

  home-manager.users.${user.name} = {
    xdg.configFile."niri/config.kdl".source = ./niri.kdl;

    programs.fuzzel.enable = true;
    programs.swaylock.enable = true;
    services.mako.enable = true;

    programs.waybar = {
      enable = true;
      systemd.enable = true;
      settings.mainBar = {
        modules-left = [ "niri/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [
          "memory"
          "pulseaudio"
          "network"
          "tray"
        ];
        memory.format = "RAM {percentage}%";
      };
    };

    services.swayidle = {
      enable = true;
      events = {
        lock = lockScreen;
        before-sleep = lockScreen;
      };
      timeouts = [
        {
          timeout = 10 * 60;
          command = lockScreen;
        }
      ];
    };

    # Warmest at night; Amsterdam, for the sunset and sunrise times
    services.wlsunset = {
      enable = true;
      latitude = 52.37;
      longitude = 4.90;
      temperature.night = 1000;
    };
  };
}

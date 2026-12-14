{
  lib,
  pkgs,
  user,
  ...
}:

{
  programs.niri.enable = true;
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

  # Plasma turned this on; niri doesn't
  services.pipewire.enable = true;
  # Without it, swaylock can't check the password and never unlocks
  security.pam.services.swaylock = { };

  environment.systemPackages = with pkgs; [
    # niri starts it when an X11 app opens
    xwayland-satellite
    # Used by the brightness and media keys in niri.kdl
    brightnessctl
    playerctl
  ];

  home-manager.users.${user.name} = {
    xdg.configFile."niri/config.kdl".source = ./niri.kdl;

    # Started by spawn-at-startup in niri.kdl
    programs.waybar = {
      enable = true;
      settings.main = {
        modules-left = [ "niri/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [
          "tray"
          "pulseaudio"
          "network"
          "battery"
        ];
      };
    };
    programs.fuzzel.enable = true;
    programs.swaylock.enable = true;
    services.mako.enable = true;
    # Warmest at night; Amsterdam, for the sunset and sunrise times
    services.wlsunset = {
      enable = true;
      latitude = 52.37;
      longitude = 4.90;
      temperature.night = 1000;
    };
  };
}

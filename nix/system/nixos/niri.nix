{
  lib,
  pkgs,
  user,
  ...
}:

{
  programs.niri.enable = true;
  programs.dux-shell.enable = true;
  systemd.user.services.dms.environment = {
    # Its QML files sit in the read-only Nix store, so watching them for edits is wasted
    DMS_DISABLE_HOT_RELOAD = "1";
    # Drops the shadows under the bar, popouts and modals; each is drawn into its own offscreen texture
    DMS_DISABLE_LAYER = "1";
  };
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

  environment.systemPackages = with pkgs; [
    # niri starts it when an X11 app opens
    xwayland-satellite
    # Used by the brightness and media keys in niri.kdl
    brightnessctl
    playerctl
  ];

  home-manager.users.${user.name} = {
    xdg.configFile."niri/config.kdl".source = ./niri.kdl;
    # dux-shell lays files in config.d over the settings.json its settings window writes
    xdg.configFile."dms/config.d/nix.json".text = builtins.toJSON {
      weatherEnabled = false;
      # Fewer animations for the VM's virtual GPU to draw
      reduceMotion = true;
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

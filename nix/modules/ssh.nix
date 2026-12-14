{
  isDarwin,
  lib,
  user,
  ...
}:

lib.mkMerge [
  {
    # The key itself is generated per machine by setup/install-macos.sh or setup/install-nixos.sh.
    # No package: UseKeychain only works with macOS's own ssh.
    home-manager.users.${user.name}.programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."*".AddKeysToAgent = "yes";
    };
  }
  (
    if isDarwin then
      {
        home-manager.users.${user.name}.programs.ssh.settings."*".UseKeychain = "yes";
        # Git signs with the agent's key, so load it before the first SSH connection
        launchd.user.agents.ssh-add.serviceConfig = {
          ProgramArguments = [
            "/usr/bin/ssh-add"
            "-q"
            "--apple-load-keychain"
          ];
          RunAtLoad = true;
        };
      }
    else
      {
        # Git signs with the agent's first key; niri.nix replaces it with GNOME Keyring's agent
        programs.ssh.startAgent = lib.mkDefault true;
      }
  )
]

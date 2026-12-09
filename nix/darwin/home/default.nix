{ config, ... }:

{
  imports = [ ./terminal-browser.nix ];

  targets.darwin = {
    copyApps.enable = false;
    currentHostDefaults."com.apple.screensaver".idleTime = 300;
  };

  # Tinycast writes its own settings
  xdg.configFile.tinycast.source = config.lib.dotfiles.mkCheckoutSymlink ./tinycast;

  programs.git.settings.credential.helper = "osxkeychain";
  programs.ssh.settings."*".UseKeychain = "yes";
}

{ config, ... }:

{
  imports = [ ./terminal-browser.nix ];

  targets.darwin = {
    copyApps.enable = false;
    currentHostDefaults."com.apple.screensaver".idleTime = 300;
  };

  xdg.configFile = config.lib.dotfiles.linkConfigDirectories {
    configDirectory = ../../../config/darwin;
    appWrittenDirectories = [ "tinycast" ];
  };

  programs.git.settings.credential.helper = "osxkeychain";
  programs.ssh.settings."*".UseKeychain = "yes";
}

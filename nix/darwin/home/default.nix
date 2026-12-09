{ config, ... }:

{
  imports = [ ./terminal-browser.nix ];

  targets.darwin = {
    copyApps.enable = false;
    currentHostDefaults."com.apple.screensaver".idleTime = 300;
  };

  xdg.configFile =
    config.lib.dotfiles.linkConfigDirectories {
      configDirectory = ../../../config/darwin;
      appWrittenDirectories = [ "tinycast" ];
    }
    // {
      # Included from config/shared/git/config
      "git/macos".text = ''
        [credential]
        	helper = osxkeychain
      '';
    };

  programs.ssh.settings."*".UseKeychain = "yes";
}

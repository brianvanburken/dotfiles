{
  asPrimaryUser,
  isDarwin,
  lib,
  user,
  ...
}:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "tinycast" ];

  # Reads and writes ~/.config/tinycast/settings.json
  system.defaults.CustomUserPreferences."com.abueammar.tinycast".settingsFileEnabled = true;
  # Tinycast writes its own settings
  home-manager.users.${user.name} =
    { config, ... }:
    {
      xdg.configFile.tinycast.source = config.lib.dotfiles.mkCheckoutSymlink ./tinycast;
    };

  # Frees Cmd-Space for Tinycast from the next login. Merged into the dict, so other shortcuts keep their settings.
  system.activationScripts.postActivation.text = ''
    for spotlight_hotkey in 64 65; do
      ${asPrimaryUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$spotlight_hotkey" '<dict><key>enabled</key><false/></dict>'
    done
  '';
}

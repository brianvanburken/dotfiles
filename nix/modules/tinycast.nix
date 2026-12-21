{
  asPrimaryUser,
  isDarwin,
  lib,
  ...
}:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "tinycast" ];

  system.defaults.CustomUserPreferences."com.abueammar.tinycast" = {
    # All settings come from iCloud, shared between Macs
    iCloudSyncEnabled = true;
    # No ~/.config/tinycast/settings.json, iCloud is the only source of settings
    settingsFileEnabled = false;
  };

  # Frees Cmd-Space for Tinycast from the next login. Merged into the dict, so other shortcuts keep their settings.
  system.activationScripts.postActivation.text = ''
    for spotlight_hotkey in 64 65; do
      ${asPrimaryUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$spotlight_hotkey" '<dict><key>enabled</key><false/></dict>'
    done
  '';
}

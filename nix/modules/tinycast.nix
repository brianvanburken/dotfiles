{
  asPrimaryUser,
  isDarwin,
  lib,
  ...
}:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "tinycast" ];

  # Settings come from iCloud, shared with Tinycast on iOS
  system.defaults.CustomUserPreferences."com.abueammar.tinycast".iCloudSyncEnabled = true;

  # Frees Cmd-Space for Tinycast from the next login. Merged into the dict, so other shortcuts keep their settings.
  system.activationScripts.postActivation.text = ''
    for spotlight_hotkey in 64 65; do
      ${asPrimaryUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$spotlight_hotkey" '<dict><key>enabled</key><false/></dict>'
    done
  '';
}

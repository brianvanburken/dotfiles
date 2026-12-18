{
  asPrimaryUser,
  isDarwin,
  lib,
  ...
}:

lib.optionalAttrs isDarwin {
  # setup/install-macos.sh has it gotten in the App Store first, mas then keeps it updated
  homebrew.masApps.Xcode = 497799835;

  # Kotlin/Native builds run xcodebuild, which the command line tools lack.
  # -runFirstLaunch installs Xcode's packages and accepts the license, also after updates.
  # The iOS platform is a separate multi-GB download, so a failed one doesn't stop the switch.
  system.activationScripts.postActivation.text = ''
    xcode-select --switch /Applications/Xcode.app
    xcodebuild -runFirstLaunch
    if ! ${asPrimaryUser} xcrun simctl runtime list | grep '^iOS ' > /dev/null; then
      ${asPrimaryUser} xcodebuild -downloadPlatform iOS \
        || echo >&2 "warning: downloading the iOS platform failed, the next switch retries"
    fi
  '';
}

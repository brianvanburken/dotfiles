{
  config,
  lib,
  pkgs,
  ...
}:

let
  primaryUser = lib.escapeShellArg config.system.primaryUser;
  # Same as nix-darwin's user defaults: the user's GUI session, which LaunchServices and hotkeys need
  asPrimaryUser = ''launchctl asuser "$(id -u -- ${primaryUser})" sudo --user=${primaryUser} --'';
in
{
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };

  system.defaults = {
    NSGlobalDomain = {
      AppleFontSmoothing = 1;
      ApplePressAndHoldEnabled = false;
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 10;
      KeyRepeat = 1;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticWindowAnimationsEnabled = false;
      NSScrollAnimationEnabled = false;
      NSWindowResizeTime = 0.001;
      "com.apple.springing.delay" = 0.2;
    };

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      expose-animation-duration = 0.0;
      orientation = "left";
      static-only = true;
    };

    finder = {
      CreateDesktop = false;
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv";
      _FXSortFoldersFirst = true;
    };

    loginwindow = {
      SHOWFULLNAME = false;
    };

    screencapture.location = "${config.users.users.${config.system.primaryUser}.home}/Downloads";

    WindowManager = {
      EnableTiledWindowMargins = false;
      GloballyEnabled = false;
      StandardHideWidgets = true;
    };

    CustomSystemPreferences."com.apple.loginwindow".RetriesUntilHint = 0;

    CustomUserPreferences = {
      NSGlobalDomain = {
        NSBrowserColumnAnimationSpeedMultiplier = 0.0;
        NSDocumentRevisionsWindowTransformAnimation = false;
        NSScrollViewRubberbanding = false;
        NSToolbarFullScreenAnimationDuration = 0.0;
        QLPanelAnimationDuration = 0.0;
      };
      # Reads and writes ~/.config/tinycast/settings.json
      "com.abueammar.tinycast".settingsFileEnabled = true;
      "com.apple.AIWritingTools".enabled = false;
      "com.apple.Passwords".isFirstLaunch = false;
      "com.apple.TextEdit" = {
        PlainTextEncoding = 4;
        PlainTextEncodingForWrite = 4;
        RichText = 0;
      };
      "com.apple.TimeMachine".DoNotOfferNewDisksForBackup = true;
      "com.apple.dock" = {
        springboard-hide-duration = 0.0;
        springboard-page-duration = 0.0;
        springboard-show-duration = 0.0;
      };
      "com.apple.finder".DisableAllAnimations = true;
    };
  };

  system.activationScripts.postActivation.text = ''
    pmset -b displaysleep 5
    pmset -c displaysleep 10

    # Frees Cmd-Space for Tinycast from the next login. Merged into the dict, so other shortcuts keep their settings.
    for spotlight_hotkey in 64 65; do
      ${asPrimaryUser} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$spotlight_hotkey" '<dict><key>enabled</key><false/></dict>'
    done

    # macOS asks to confirm, unless Firefox already is the default. Right after Homebrew
    # installs Firefox, macOS may not know it yet; the next switch then sets it.
    echo >&2 "setting the default browser..."
    ${asPrimaryUser} ${lib.getExe pkgs.defaultbrowser} firefox || true
  '';

  security.pam.services.sudo_local.touchIdAuth = true;
}

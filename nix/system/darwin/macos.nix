{ config, ... }:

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
      AppleShowScrollBars = "WhenScrolling";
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

    ".GlobalPreferences"."com.apple.mouse.scaling" = 1.0;

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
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
        QLPanelAnimationDuration = 0.0;
        "com.apple.scrollwheel.scaling" = 0.75;
      };
      "com.apple.Passwords".isFirstLaunch = false;
      "com.apple.TextEdit" = {
        PlainTextEncoding = 4;
        PlainTextEncodingForWrite = 4;
        RichText = 0;
      };
      "com.apple.TimeMachine".DoNotOfferNewDisksForBackup = true;
      "com.apple.finder".DisableAllAnimations = true;
    };
  };

  system.activationScripts.postActivation.text = ''
    pmset -b displaysleep 5
    pmset -c displaysleep 10
  '';

  security.pam.services.sudo_local.touchIdAuth = true;
}

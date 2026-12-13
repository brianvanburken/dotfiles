{
  config,
  isDarwin,
  lib,
  user,
  ...
}:

let
  # Where Android Studio's setup wizard installs the SDK
  androidHome = "${config.users.users.${user.name}.home}/Library/Android/sdk";
in
lib.optionalAttrs isDarwin {
  homebrew.casks = [ "android-studio" ];

  # For Gradle and adb in the shell, as the Kotlin Multiplatform setup asks
  environment.variables = {
    ANDROID_HOME = androidHome;
    # The JetBrains Runtime bundled with Android Studio. /usr/bin/java follows JAVA_HOME.
    JAVA_HOME = "/Applications/Android Studio.app/Contents/jbr/Contents/Home";
  };
  environment.systemPath = [ "${androidHome}/platform-tools" ];
}

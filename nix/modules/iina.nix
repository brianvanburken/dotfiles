{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "iina" ];

  # IINA has no preference for subtitle scale, so pass it to mpv directly
  system.defaults.CustomUserPreferences."com.colliderli.iina" = {
    enableAdvancedSettings = true;
    userOptions = [
      [
        "sub-scale"
        "0.5"
      ]
    ];
  };
}

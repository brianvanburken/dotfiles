{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "flux-app" ];

  system.defaults.CustomUserPreferences."org.herf.Flux" = {
    # Bedtime color temperature in Kelvin
    lateColorTemp = 800;

    # Manual location so sunrise and sunset times are right without Location Services
    locationType = "L";
    location = "51.959170,5.568060";
    locationTextField = "Rhenen, The Netherlands";

    # Minutes after midnight, 06:00
    wakeTime = 6 * 60;

    # Switch macOS to Dark Mode at sunset
    darkTheme = 1;
  };
}

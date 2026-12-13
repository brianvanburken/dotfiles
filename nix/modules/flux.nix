{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin {
  homebrew.casks = [ "flux-app" ];

  # Bedtime color temperature in Kelvin
  system.defaults.CustomUserPreferences."org.herf.Flux".lateColorTemp = 800;
}

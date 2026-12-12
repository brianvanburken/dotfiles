{
  isDarwin,
  lib,
  pkgs,
  ...
}:

if isDarwin then
  { homebrew.casks = [ "spotify" ]; }
else
  {
    allowedUnfreePackageNames = [ "spotify" ];
    # Only exists for x86_64-linux, so other platforms skip it
    environment.systemPackages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) [
      pkgs.spotify
    ];
  }

{
  isDarwin,
  lib,
  pkgs,
  ...
}:

if isDarwin then
  { homebrew.casks = [ "proton-mail" ]; }
else
  {
    # Only exists for x86_64-linux, so other platforms skip it
    environment.systemPackages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) [
      pkgs.protonmail-desktop
    ];
  }

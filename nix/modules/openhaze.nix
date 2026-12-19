{
  isDarwin,
  lib,
  pkgs,
  ...
}:

lib.optionalAttrs isDarwin {
  environment.systemPackages = [ (pkgs.callPackage ../packages/openhaze.nix { }) ];
}

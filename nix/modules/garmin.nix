{ isDarwin, pkgs, ... }:

if isDarwin then
  { homebrew.casks = [ "garmin-express" ]; }
else
  {
    environment.systemPackages = [ (pkgs.callPackage ../packages/openexpress.nix { }) ];
    # openExpress reaches Garmin watches over MTP
    services.gvfs.enable = true;
  }

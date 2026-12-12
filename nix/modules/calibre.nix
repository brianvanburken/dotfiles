{ isDarwin, pkgs, ... }:

if isDarwin then
  { homebrew.casks = [ "calibre" ]; }
else
  { environment.systemPackages = [ pkgs.calibre ]; }

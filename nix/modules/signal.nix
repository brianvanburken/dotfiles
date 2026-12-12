{ isDarwin, pkgs, ... }:

if isDarwin then
  { homebrew.casks = [ "signal" ]; }
else
  { environment.systemPackages = [ pkgs.signal-desktop ]; }

{ isDarwin, pkgs, ... }:

if isDarwin then
  { homebrew.casks = [ "protonvpn" ]; }
else
  { environment.systemPackages = [ pkgs.proton-vpn ]; }

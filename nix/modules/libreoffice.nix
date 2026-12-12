{ isDarwin, pkgs, ... }:

if isDarwin then
  { homebrew.casks = [ "libreoffice" ]; }
else
  {
    # Qt build so it matches Plasma's theme and file dialogs
    environment.systemPackages = [ pkgs.libreoffice-qt ];
  }

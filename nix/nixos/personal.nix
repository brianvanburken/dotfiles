{ pkgs, ... }:

{
  imports = [ ../shared/claude.nix ];

  environment.systemPackages = with pkgs; [
    calibre
    (callPackage ./openexpress.nix { })
    proton-vpn
    signal-desktop
  ];
  # openExpress reaches Garmin watches over MTP
  services.gvfs.enable = true;
}

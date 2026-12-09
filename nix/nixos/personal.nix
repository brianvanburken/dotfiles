{ lib, pkgs, ... }:

{
  imports = [ ../shared/personal.nix ];

  # Some apps only exist for x86_64-linux, so other platforms skip them
  environment.systemPackages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) (
    with pkgs;
    [
      calibre
      (callPackage ./openexpress.nix { })
      proton-pass
      proton-vpn
      protonmail-desktop
      signal-desktop
    ]
  );
  # openExpress reaches Garmin watches over MTP
  services.gvfs.enable = true;
}

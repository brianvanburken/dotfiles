{ pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../packages/vimhjkl.nix { }) ];
}

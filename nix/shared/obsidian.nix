{
  lib,
  options,
  pkgs,
  ...
}:

{
  config = lib.mkMerge [
    {
      firefox.extraExtensions."clipper@obsidian.md" = {
        slug = "web-clipper-obsidian";
        allowInPrivate = false;
      };
    }
    # Macs install apps with Homebrew, NixOS from nixpkgs
    (
      if options ? homebrew then
        { homebrew.casks = [ "obsidian" ]; }
      else
        { environment.systemPackages = [ pkgs.obsidian ]; }
    )
  ];
}

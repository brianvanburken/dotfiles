{
  isDarwin,
  lib,
  options,
  pkgs,
  ...
}:

lib.mkMerge [
  (
    if isDarwin then
      { homebrew.casks = [ "obsidian" ]; }
    else
      {
        allowedUnfreePackageNames = [ "obsidian" ];
        environment.systemPackages = [ pkgs.obsidian ];
      }
  )
  # Only on machines with ./firefox.nix
  (lib.optionalAttrs (options ? firefox) {
    firefox.extraExtensions."clipper@obsidian.md" = {
      slug = "web-clipper-obsidian";
      allowInPrivate = false;
    };
  })
]

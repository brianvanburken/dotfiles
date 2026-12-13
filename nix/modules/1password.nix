{
  isDarwin,
  lib,
  options,
  ...
}:

lib.mkMerge [
  (
    if isDarwin then
      { homebrew.casks = [ "1password" ]; }
    else
      {
        allowedUnfreePackageNames = [ "1password" ];
        programs._1password-gui.enable = true;
      }
  )
  # Only on machines with ./firefox.nix
  (lib.optionalAttrs (options ? firefox) {
    firefox.extraExtensions."{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
      slug = "1password-x-password-manager";
      allowInPrivate = true;
    };
  })
]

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
      { homebrew.casks = [ "proton-pass" ]; }
    else
      {
        # Only exists for x86_64-linux, so other platforms skip it
        environment.systemPackages = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) [
          pkgs.proton-pass
        ];
      }
  )
  # Only on machines with ./firefox.nix
  (lib.optionalAttrs (options ? firefox) {
    firefox.extraExtensions."78272b6fa58f4a1abaac99321d503a20@proton.me" = {
      slug = "proton-pass";
      allowInPrivate = true;
    };
  })
]

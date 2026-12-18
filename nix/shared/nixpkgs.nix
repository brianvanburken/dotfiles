{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  options.allowedUnfreePackageNames = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Names of the unfree packages that modules install, like spotify.";
  };

  config = {
    nixpkgs.config.allowUnfreePredicate =
      pkg: lib.elem (lib.getName pkg) config.allowedUnfreePackageNames;

    # Shares the unfree allowlist above
    _module.args.pkgsUnstable = import inputs.nixpkgs-unstable {
      inherit (pkgs.stdenv.hostPlatform) system;
      inherit (config.nixpkgs) config;
    };
  };
}

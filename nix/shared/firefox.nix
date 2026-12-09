{
  config,
  lib,
  user,
  ...
}:

{
  options.firefox = {
    extraExtensions = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Extensions force-installed by this machine's profiles: extension ID to its addons.mozilla.org slug.";
    };
    policies = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = "Enterprise policies, applied by the macOS and NixOS Firefox modules.";
    };
  };

  config.firefox.policies = import ./firefox-policies.nix {
    inherit lib;
    homeDirectory = config.users.users.${user.name}.home;
    inherit (config.firefox) extraExtensions;
  };
}

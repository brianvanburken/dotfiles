{
  config,
  lib,
  user,
  ...
}:

{
  options.firefox = {
    extraExtensionInstallUrls = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Extensions force-installed on this machine only, by extension ID.";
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
    inherit (config.firefox) extraExtensionInstallUrls;
  };
}

{
  config,
  lib,
  user,
  ...
}:

{
  options.firefox = {
    extraExtensions = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            slug = lib.mkOption {
              type = lib.types.str;
              description = "The extension's slug on addons.mozilla.org.";
            };
            allowInPrivate = lib.mkOption {
              type = lib.types.bool;
              description = "Whether the extension runs in private windows.";
            };
          };
        }
      );
      default = { };
      description = "Extensions force-installed by this machine's profiles, by extension ID.";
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

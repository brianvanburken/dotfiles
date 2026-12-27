{
  asPrimaryUser,
  config,
  isDarwin,
  lib,
  pkgs,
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
      description = "Extensions force-installed by this machine's modules, by extension ID.";
    };
    sitesKeptOnExit = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Origins whose cookies and site data survive the clear on exit. Firefox matches by host, so one entry covers every port and scheme.";
    };
    policies = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = "Enterprise policies, applied below on macOS and NixOS.";
    };
  };

  config = lib.mkMerge [
    {
      firefox.policies = import ./firefox/policies.nix {
        inherit lib;
        homeDirectory = config.users.users.${user.name}.home;
        inherit (config.firefox) extraExtensions sitesKeptOnExit;
      };
    }
    (
      if isDarwin then
        {
          homebrew.casks = [ "firefox" ];

          # Enterprise policies for the Homebrew Firefox; check them in about:policies.
          # Activation runs as root, so a bare domain would land in /var/root instead.
          system.defaults.CustomSystemPreferences."/Library/Preferences/org.mozilla.firefox" =
            config.firefox.policies
            // {
              EnterprisePoliciesEnabled = true;
            };

          # macOS asks to confirm, unless Firefox already is the default. Right after Homebrew
          # installs Firefox, macOS may not know it yet; the next switch then sets it.
          system.activationScripts.postActivation.text = ''
            echo >&2 "setting the default browser..."
            ${asPrimaryUser} ${lib.getExe pkgs.defaultbrowser} firefox || true
          '';
        }
      else
        {
          programs.firefox = {
            enable = true;
            inherit (config.firefox) policies;
          };
        }
    )
  ];
}

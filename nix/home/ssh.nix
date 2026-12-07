{ lib, pkgs, ... }:

{
  # The key itself is generated per machine by setup/install-macos.sh.
  # No package: UseKeychain only works with macOS's own ssh.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin { UseKeychain = "yes"; };
  };
}

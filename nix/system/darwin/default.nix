{
  config,
  inputs,
  lib,
  user,
  ...
}:

let
  primaryUser = lib.escapeShellArg config.system.primaryUser;
in
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../../shared
    ./homebrew.nix
    ./macos.nix
  ];

  # setup/install-macos.sh only supports Apple Silicon
  nixpkgs.hostPlatform = "aarch64-darwin";
  # Determinate Nix manages Nix itself
  nix.enable = false;
  # System-wide, so the daemon accepts it and activation can't recreate ~/.nix-profile and ~/.nix-defexpr
  environment.etc."nix/nix.custom.conf" = {
    text = ''
      use-xdg-base-directories = true
    '';
    # The installer's placeholder, which only holds comments
    knownSha256Hashes = [ "3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa" ];
  };
  system.primaryUser = user.name;
  # Prefix for activation commands. Same as nix-darwin's user defaults: the user's GUI session,
  # which LaunchServices and hotkeys need.
  _module.args.asPrimaryUser = ''launchctl asuser "$(id -u -- ${primaryUser})" sudo --user=${primaryUser} --'';

  networking.applicationFirewall.enable = true;

  users.users.${user.name}.home = "/Users/${user.name}";
  home-manager.users.${user.name}.targets.darwin = {
    copyApps.enable = false;
    currentHostDefaults."com.apple.screensaver".idleTime = 300;
  };
}

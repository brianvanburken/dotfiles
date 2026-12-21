{
  config,
  inputs,
  lib,
  pkgs,
  user,
  ...
}:

{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    user = user.name;
    # Replaces a Homebrew installed by its own script, keeping the installed packages
    autoMigrate = true;
    mutableTaps = false;
    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
    };
    # PATH comes from environment.systemPath below, `brew shellenv` would slow startup
    enableFishIntegration = false;
  };

  homebrew = {
    enable = true;
    # Upgrades to the versions pinned in flake.lock
    onActivation.upgrade = true;
    onActivation.cleanup = "zap";
    # Listed so cleanup doesn't untap them
    taps = builtins.attrNames config.nix-homebrew.taps;
  };

  environment.systemPath = [
    "${config.homebrew.prefix}/bin"
    "${config.homebrew.prefix}/sbin"
  ];

  # Read by every brew run, so these also apply during activation, which runs under sudo
  # without the shell's variables. Without XDG_CONFIG_HOME, brew falls back to ~/.homebrew.
  # Without the Xcode command line tools, brew would install its own git, which cleanup then zaps.
  environment.etc."homebrew/brew.env".text = ''
    HOMEBREW_GIT_PATH=${lib.getExe pkgs.git}
    HOMEBREW_NO_ANALYTICS=1
    HOMEBREW_NO_AUTO_UPDATE=1
    HOMEBREW_NO_EMOJI=1
    HOMEBREW_NO_ENV_HINTS=1
    HOMEBREW_XDG_CONFIG_HOME=${config.users.users.${user.name}.home}/.config
  '';

  # Bundle cleanup already removes unused dependencies, so no `brew autoremove`
  system.activationScripts.homebrew.text = lib.mkAfter ''
    echo >&2 "Homebrew cleanup..."
    sudo --user=${lib.escapeShellArg config.homebrew.user} --set-home \
      ${config.homebrew.prefix}/bin/brew cleanup --scrub
  '';
}

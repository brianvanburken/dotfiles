{ pkgs, user, ... }:

{
  environment.systemPackages = [ pkgs.ripgrep ];

  home-manager.users.${user.name}.programs.ripgrep = {
    enable = true;
    # Installed for every user above
    package = null;
    # Read through RIPGREP_CONFIG_PATH from ./fish-variables.fish
    arguments = [
      "--hidden"
      "--ignore-case"
      "--no-column"
      "--no-heading"
      "--no-line-number"
      "--trim"
    ];
  };
}

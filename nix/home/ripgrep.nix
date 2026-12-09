{
  programs.ripgrep = {
    enable = true;
    # Installed for every user by nix/shared/packages.nix
    package = null;
    # Read through RIPGREP_CONFIG_PATH from nix/home/fish-variables.fish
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

{
  imports = [
    ../../darwin
    ../../modules/android-studio.nix
    ../../modules/cli-tools.nix
    ../../modules/direnv.nix
    ../../modules/firefox.nix
    ../../modules/fish.nix
    ../../modules/flux.nix
    ../../modules/ghostty.nix
    ../../modules/git.nix
    ../../modules/gitleaks.nix
    ../../modules/neovim.nix
    ../../modules/obsidian.nix
    ../../modules/ripgrep.nix
    ../../modules/ssh.nix
    ../../modules/tinycast.nix
    ../../modules/xcode.nix
  ];

  system.stateVersion = 7;
}

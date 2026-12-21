{
  imports = [
    ../../system/darwin
    ../../modules/1password.nix
    ../../modules/android-studio.nix
    ../../modules/claude-desktop.nix
    ../../modules/claude.nix
    ../../modules/cli-tools.nix
    ../../modules/direnv.nix
    ../../modules/figma.nix
    ../../modules/firefox.nix
    ../../modules/fish.nix
    ../../modules/flux.nix
    ../../modules/ghostty.nix
    ../../modules/git.nix
    ../../modules/gitleaks.nix
    ../../modules/neovim.nix
    ../../modules/notion.nix
    ../../modules/obsidian.nix
    ../../modules/ripgrep.nix
    ../../modules/slack.nix
    ../../modules/ssh.nix
    ../../modules/tailscale.nix
    ../../modules/tinycast.nix
    ../../modules/xcode.nix
  ];

  firefox.extraExtensions = {
    "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}" = {
      slug = "refined-github-";
      allowInPrivate = false;
    };
  };

  system.stateVersion = 7;
}

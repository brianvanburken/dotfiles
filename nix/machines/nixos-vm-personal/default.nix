{ pkgs, user, ... }:

{
  imports = [
    ../../system/nixos
    ../../system/nixos/niri.nix
    ../../modules/alacritty.nix
    ../../modules/claude.nix
    ../../modules/cli-tools.nix
    ../../modules/codex.nix
    ../../modules/direnv.nix
    ../../modules/firefox.nix
    ../../modules/fish.nix
    ../../modules/git.nix
    ../../modules/gitleaks.nix
    ../../modules/neovim.nix
    ../../modules/ripgrep.nix
    ../../modules/ssh.nix
    ../../modules/vimhjkl.nix
    # Written by setup/install-nixos.sh
    ./hardware-configuration.nix
  ];

  # The VM's GPU draws no text in Alacritty, so Alacritty renders on the CPU.
  # Only Alacritty: niri refuses to run on software rendering.
  home-manager.users.${user.name}.programs.alacritty.package = pkgs.symlinkJoin {
    inherit (pkgs.alacritty) pname version;
    paths = [ pkgs.alacritty ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = "wrapProgram $out/bin/alacritty --set LIBGL_ALWAYS_SOFTWARE 1";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

{ pkgs, user, ... }:

{
  imports = [
    ../../nixos
    ../../nixos/niri.nix
    ../../nixos/personal.nix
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

  # Must match the release this machine was installed with
  system.stateVersion = "26.11";
}

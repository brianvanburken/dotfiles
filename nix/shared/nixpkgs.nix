{ lib, ... }:

{
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    lib.elem (lib.getName pkg) [
      "claude-code"
      "copilot-language-server"
      "obsidian"
      "spotify"
    ];
}

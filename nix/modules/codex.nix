{
  config,
  inputs,
  lib,
  pkgsUnstable,
  user,
  ...
}:

let
  # The mattpocock skills ship only a Claude Code plugin manifest, so Codex gets them one by one
  mattpocockSkillPaths =
    (lib.importJSON "${inputs.mattpocock-skills}/.claude-plugin/plugin.json").skills;
  mattpocockSkills = lib.listToAttrs (
    map (
      skillPath: lib.nameValuePair (baseNameOf skillPath) "${inputs.mattpocock-skills}/${skillPath}"
    ) mattpocockSkillPaths
  );
in
{
  imports = [
    ./python.nix
    ./strings.nix
  ];

  home-manager.users.${user.name}.programs.codex = {
    enable = true;
    # New models need a new Codex
    package = pkgsUnstable.codex;
    # Codex writes its own settings, such as trusted projects
    mutableSettings = true;
    # Mirrors the Claude Code statusline
    settings.tui.status_line = [
      "model-with-reasoning"
      "context-used"
      "five-hour-limit"
      "weekly-limit"
    ];
    context = ./agents/AGENTS.md;
    skills = import ./agents/skills.nix { inherit inputs; } // mattpocockSkills;
  };
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CODEX_HOME =
    config.home-manager.users.${user.name}.home.sessionVariables.CODEX_HOME;
}

{
  config,
  pkgs,
  inputs,
  ...
}:

{
  programs.claude-code = {
    enable = true;
    package = pkgs.unstable.claude-code;
    configDir = "${config.xdg.configHome}/claude";
    context = ./claude/CLAUDE.md;
    plugins.mattpocock-skills = inputs.mattpocock-skills;
    skills = {
      yt-dlp = ./claude/skills/yt-dlp/SKILL.md;
      rust-skills = "${inputs.rust-skills}";
    };
  };

  home.file."${config.programs.claude-code.configDir}/statusline-command.sh".source =
    ./claude/statusline-command.sh;

  # Claude Code writes its own settings
  home.file."${config.programs.claude-code.configDir}/settings.json".source =
    config.lib.dotfiles.mkCheckoutSymlink ./claude/settings.json;
}

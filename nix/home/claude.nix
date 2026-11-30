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
    plugins = [ inputs.mattpocock-skills ];
    skills = {
      yt-dlp = ./claude/skills/yt-dlp/SKILL.md;
      rust-skills = "${inputs.rust-skills}";
    };
  };

  home.file."${config.programs.claude-code.configDir}/statusline-command.sh".source =
    ./claude/statusline-command.sh;

  # Linked to the checkout so Claude Code can write its own settings
  home.file."${config.programs.claude-code.configDir}/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Developer/personal/dotfiles/nix/home/claude/settings.json";
}

{
  config,
  inputs,
  pkgs,
  user,
  ...
}:

{
  allowedUnfreePackageNames = [ "claude-code" ];
  # The statusline reads Claude Code's JSON with jq
  environment.systemPackages = [ pkgs.jq ];
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CLAUDE_CONFIG_DIR =
    config.home-manager.users.${user.name}.programs.claude-code.configDir;

  home-manager.users.${user.name} =
    { config, ... }:
    {
      programs.claude-code = {
        enable = true;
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
    };
}

{ config, user, ... }:

{
  home-manager.users.${user.name}.imports = [ ../home/claude.nix ];
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CLAUDE_CONFIG_DIR =
    config.home-manager.users.${user.name}.programs.claude-code.configDir;

  firefox.extraExtensions = {
    "{d0210f13-a970-4f1e-8322-0f76ec80adde}" = "instapaper-official";
    "78272b6fa58f4a1abaac99321d503a20@proton.me" = "proton-pass";
    "nl-NL@dictionaries.addons.mozilla.org" = "woordenboek-nederlands";
  };
}

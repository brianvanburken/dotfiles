{ config, user, ... }:

{
  home-manager.users.${user.name}.imports = [ ../home/claude.nix ];
  # Home Manager does not manage fish, so its session variables never load
  environment.variables.CLAUDE_CONFIG_DIR =
    config.home-manager.users.${user.name}.programs.claude-code.configDir;

  firefox.extraExtensions = {
    "{d0210f13-a970-4f1e-8322-0f76ec80adde}" = {
      slug = "instapaper-official";
      allowInPrivate = false;
    };
    "78272b6fa58f4a1abaac99321d503a20@proton.me" = {
      slug = "proton-pass";
      allowInPrivate = true;
    };
    "nl-NL@dictionaries.addons.mozilla.org" = {
      slug = "woordenboek-nederlands";
      allowInPrivate = true;
    };
    "gdpr@cavi.au.dk" = {
      slug = "consent-o-matic";
      allowInPrivate = false;
    };
  };
}

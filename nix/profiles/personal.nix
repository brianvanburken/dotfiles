# Apps and accounts for private use; Mac-only ones do nothing on NixOS
{
  imports = [
    ../modules/backblaze.nix
    ../modules/calibre.nix
    ../modules/claude-desktop.nix
    ../modules/claude.nix
    ../modules/cleanmymac.nix
    ../modules/codex.nix
    ../modules/firefox.nix
    ../modules/garmin.nix
    ../modules/proton-mail.nix
    ../modules/proton-pass.nix
    ../modules/proton-vpn.nix
    ../modules/signal.nix
    ../modules/synology-drive.nix
    ../modules/vimhjkl.nix
    ../modules/whatsapp.nix
    ../modules/yt-dlp.nix
  ];

  firefox.extraExtensions = {
    "{d0210f13-a970-4f1e-8322-0f76ec80adde}" = {
      slug = "instapaper-official";
      allowInPrivate = false;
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

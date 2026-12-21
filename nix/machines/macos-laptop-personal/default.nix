{
  imports = [
    ../../system/darwin
    ../../modules/backblaze.nix
    ../../modules/brother-printer.nix
    ../../modules/calibre.nix
    ../../modules/claude-desktop.nix
    ../../modules/claude.nix
    ../../modules/cleanmymac.nix
    ../../modules/cli-tools.nix
    ../../modules/codex.nix
    ../../modules/direnv.nix
    ../../modules/firefox.nix
    ../../modules/fish.nix
    ../../modules/flux.nix
    ../../modules/garmin.nix
    ../../modules/ghostty.nix
    ../../modules/git.nix
    ../../modules/gitleaks.nix
    ../../modules/iina.nix
    ../../modules/keka.nix
    ../../modules/libreoffice.nix
    ../../modules/neovim.nix
    ../../modules/obsidian.nix
    ../../modules/openhaze.nix
    ../../modules/proton-mail.nix
    ../../modules/proton-pass.nix
    ../../modules/proton-vpn.nix
    ../../modules/ripgrep.nix
    ../../modules/signal.nix
    ../../modules/spotify.nix
    ../../modules/ssh.nix
    ../../modules/synology-drive.nix
    ../../modules/terminal-browser.nix
    ../../modules/tinycast.nix
    ../../modules/vimhjkl.nix
    ../../modules/whatsapp.nix
    ../../modules/yt-dlp.nix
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

  system.stateVersion = 7;
}

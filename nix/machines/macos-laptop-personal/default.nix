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
    ../../modules/tinycast.nix
    ../../modules/vimhjkl.nix
    ../../modules/yt-dlp.nix
  ];

  firefox.extraExtensions = {
    "readeck@readeck.com" = {
      slug = "readeck";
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

  # The NAS
  firefox.sitesKeptOnExit = [ "http://192.168.1.4" ];

  system.stateVersion = 7;
}

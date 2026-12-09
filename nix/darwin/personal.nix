{ inputs, ... }:

{
  imports = [ ../shared/personal.nix ];

  nix-homebrew.taps."s-sigdel/homebrew-tap" = inputs.homebrew-s-sigdel-tap;

  homebrew = {
    # Trusted in the Brewfile: bundle cleanup replaces trust entries with the Brewfile's
    brews = [
      {
        name = "s-sigdel/tap/vimhjkl";
        trusted = true;
      }
    ];
    casks = [
      "backblaze"
      "calibre"
      "claude"
      "cleanmymac"
      "garmin-express"
      "proton-mail"
      "proton-pass"
      "protonvpn"
      "signal"
      "synology-drive"
      "whatsapp"
    ];
  };
}

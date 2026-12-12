{
  inputs,
  isDarwin,
  lib,
  ...
}:

lib.optionalAttrs isDarwin {
  nix-homebrew.taps."s-sigdel/homebrew-tap" = inputs.homebrew-s-sigdel-tap;
  # Trusted in the Brewfile: bundle cleanup replaces trust entries with the Brewfile's
  homebrew.brews = [
    {
      name = "s-sigdel/tap/vimhjkl";
      trusted = true;
    }
  ];
}

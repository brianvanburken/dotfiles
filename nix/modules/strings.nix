{
  isDarwin,
  lib,
  pkgs,
  ...
}:

let
  # The other cctools binaries, such as ar and strip, would shadow Xcode's toolchain
  stringsOnly = pkgs.runCommand "strings" { } ''
    mkdir -p $out/bin
    ln -s ${pkgs.cctools}/bin/strings $out/bin/strings
  '';
in
lib.optionalAttrs isDarwin {
  # LLMs inspect binaries with strings. This shadows the /usr/bin/strings stub,
  # which pops up the command line tools installer.
  environment.systemPackages = [ stringsOnly ];
}

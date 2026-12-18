{
  isDarwin,
  lib,
  pkgs,
  ...
}:

let
  # A fixed path outside the Nix store, so the queue survives garbage collection and updates
  filterDirectory = "/Library/Printers/brlaser";
  queueName = "Brother_HL_1110_series";
  # No serial number, so any HL-1110 on USB matches
  deviceUri = "usb://Brother/HL-1110%20series";

  # The native arm64 brlaser filter, taken from the Mac Printer Drivers package without its
  # other drivers and AirPrint app. nixpkgs builds brlaser for Linux only, and Brother's
  # own driver is Intel-only.
  brlaser = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "brlaser-hl-1110";
    version = "2.1.3";

    src = pkgs.fetchurl {
      url = "https://github.com/theshiver/apple-silicon-printer-drivers/releases/download/v${version}/Mac-Printer-Drivers-${version}.pkg";
      hash = "sha256-xIoIHKRBw147oThqwgJN5MoHmhGHtsZNktu//SB78wU=";
    };

    nativeBuildInputs = [
      pkgs.cpio
      pkgs.xar
    ];

    unpackPhase = ''
      xar -xf $src component.pkg/Payload
      gunzip -c component.pkg/Payload | cpio -idm --quiet
    '';

    installPhase = ''
      install -Dm755 Library/Printers/Gutenprint/libexec/rastertobrlaser $out/libexec/rastertobrlaser
      install -Dm644 Library/Printers/Gutenprint/share/brlaser/ppd/brlaser-hl-1110.ppd $out/share/ppd/brlaser-hl-1110.ppd
      substituteInPlace $out/share/ppd/brlaser-hl-1110.ppd \
        --replace-fail /Library/Printers/Gutenprint/libexec/rastertobrlaser ${filterDirectory}/rastertobrlaser
    '';
  };
in
lib.optionalAttrs isDarwin {
  # CUPS refuses a filter that isn't owned by root
  system.activationScripts.postActivation.text = ''
    install -d -o root -g wheel -m 755 ${filterDirectory}
    install -o root -g wheel -m 755 ${brlaser}/libexec/rastertobrlaser ${filterDirectory}/rastertobrlaser

    # Only when the queue is missing or uses another driver, so settings from Printers & Scanners stay
    if ! grep -qs ${filterDirectory} /etc/cups/ppd/${queueName}.ppd; then
      lpadmin -p ${queueName} -E -v ${lib.escapeShellArg deviceUri} \
        -P ${brlaser}/share/ppd/brlaser-hl-1110.ppd -D "Brother HL-1110 series" \
        -o printer-is-shared=false
    fi
  '';
}

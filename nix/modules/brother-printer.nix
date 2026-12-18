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

  # The native brlaser filter, built from source. nixpkgs marks it Linux-only, and Brother's
  # own driver is Intel-only. Relinked against macOS's libcups, so Nix's CUPS is only needed
  # to build it and stays out of the closure.
  brlaser = pkgs.brlaser.overrideAttrs (old: {
    postInstall = ''
      ppdc -I ${pkgs.cups}/share/cups/ppdc -d ppd $out/share/cups/drv/brlaser.drv
      install -Dm644 ppd/br1110.ppd $out/share/ppd/brlaser-hl-1110.ppd
      substituteInPlace $out/share/ppd/brlaser-hl-1110.ppd \
        --replace-fail " rastertobrlaser" " ${filterDirectory}/rastertobrlaser"
      install_name_tool -change ${lib.getLib pkgs.cups}/lib/libcups.2.dylib /usr/lib/libcups.2.dylib \
        $out/lib/cups/filter/rastertobrlaser
    '';
    meta = old.meta // {
      platforms = lib.platforms.darwin;
    };
  });
in
lib.optionalAttrs isDarwin {
  # CUPS refuses a filter that isn't owned by root
  system.activationScripts.postActivation.text = ''
    install -d -o root -g wheel -m 755 ${filterDirectory}
    install -o root -g wheel -m 755 ${brlaser}/lib/cups/filter/rastertobrlaser ${filterDirectory}/rastertobrlaser

    # Only when the queue is missing or uses another driver, so settings from Printers & Scanners stay
    if ! grep -qs ${filterDirectory} /etc/cups/ppd/${queueName}.ppd; then
      lpadmin -p ${queueName} -E -v ${lib.escapeShellArg deviceUri} \
        -P ${brlaser}/share/ppd/brlaser-hl-1110.ppd -D "Brother HL-1110 series" \
        -o printer-is-shared=false
    fi
  '';
}

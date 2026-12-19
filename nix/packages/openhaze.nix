# Dims background windows; upstream only ships a DMG, no Homebrew cask
{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
}:

stdenvNoCC.mkDerivation rec {
  pname = "openhaze";
  # 0.8.0 redraws its menu-bar icon in an endless loop that keeps a CPU core busy
  version = "0.7.1";

  src = fetchurl {
    url = "https://github.com/jay739/openhaze/releases/download/v${version}/OpenHaze-${version}-macOS.dmg";
    hash = "sha256-4E4KWb8XZhmNdUmJotaX9nHQ/q7tlQ+Fn7kfg7cES8s=";
  };

  nativeBuildInputs = [ undmg ];
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R OpenHaze.app $out/Applications
    runHook postInstall
  '';

  # Changing the binary would break its ad-hoc signature
  dontFixup = true;

  meta = {
    description = "Dims background windows so the focused one stands out";
    homepage = "https://github.com/jay739/openhaze";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}

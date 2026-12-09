# Garmin Express for Linux; upstream only ships a Flatpak
{
  lib,
  python3Packages,
  fetchFromGitHub,
  copyDesktopItems,
  makeDesktopItem,
  wrapGAppsHook4,
  gobject-introspection,
  gtk4,
  libadwaita,
  libshumate,
  webkitgtk_6_0,
  glib,
  libusb1,
  _7zz,
}:

let
  iconName = "io.github.tomaszbojanowski.OpenExpress";
  # Outside Flatpak the window uses this ID, which the desktop file must match
  appId = "${iconName}.Devel";
in
python3Packages.buildPythonApplication rec {
  pname = "openexpress";
  version = "0.17.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "TomaszBojanowski";
    repo = "openExpress";
    tag = "v${version}";
    hash = "sha256-RgNs6KKMB+pdJHlrQujG+kAS7Ep7XiVO1UA1+Z1uFfA=";
  };

  # find_library can't search the store
  postPatch = ''
    substituteInPlace openexpress/device/ptp.py \
      --replace-fail 'ctypes.util.find_library("usb-1.0") or "libusb-1.0.so.0"' \
                     '"${lib.getLib libusb1}/lib/libusb-1.0.so.0"'
  '';

  build-system = [ python3Packages.setuptools ];
  dependencies = with python3Packages; [
    mutagen
    pygobject3
    requests
  ];

  nativeBuildInputs = [
    copyDesktopItems
    gobject-introspection
    wrapGAppsHook4
  ];
  buildInputs = [
    gtk4
    libadwaita
    libshumate
    webkitgtk_6_0
  ];

  desktopItems = [
    (makeDesktopItem {
      name = appId;
      desktopName = "openExpress";
      exec = "openexpress gui";
      icon = iconName;
      categories = [
        "Utility"
        "GTK"
      ];
      startupNotify = true;
    })
  ];

  postInstall = ''
    install -Dm644 openexpress/data/${iconName}.svg \
      $out/share/icons/hicolor/scalable/apps/${iconName}.svg
  '';

  # One wrapper instead of two: the Python one also gets the GTK environment
  dontWrapGApps = true;
  preFixup = ''
    makeWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      --prefix PATH : ${
        lib.makeBinPath [
          glib.bin # `gio copy` writes to the watch
          _7zz # unpacks the Garmin Express installer
        ]
      }
    )
  '';

  pythonImportsCheck = [ "openexpress" ];

  meta = {
    description = "Unofficial Linux app for Garmin watches and bike computers";
    homepage = "https://github.com/TomaszBojanowski/openExpress";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "openexpress";
  };
}

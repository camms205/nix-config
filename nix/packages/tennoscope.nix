{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  glib,
  glib-networking,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  cairo,
  pango,
  gdk-pixbuf,
  atk,
  wayland,
  libgbm,
  libGL,
  libxkbcommon,
  pipewire,
  dbus,
  libxcb,
  tesseract,
  xdg-utils,
  xwininfo,
}:

stdenv.mkDerivation rec {
  pname = "tennoscope";
  version = "0.15.1";

  src = fetchurl {
    url = "https://github.com/Deftera186/tennoscope/releases/download/v${version}/TennoScope_${version}_amd64.deb";
    hash = "sha256-fgoFcJ3QVvDtBSr7Hu3VSj0l+CewJ7+mcCrtH36EyuI=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    glib-networking # TLS for WebKit / reqwest-style HTTPS via GIO
    gtk3
    webkitgtk_4_1
    libsoup_3
    cairo
    pango
    gdk-pixbuf
    atk
    wayland
    libgbm
    libGL
    libxkbcommon
    pipewire
    dbus
    libxcb
  ];

  # Libraries the binary may dlopen at runtime
  runtimeDependencies = [
    wayland
    libgbm
    libGL
    libxkbcommon
    pipewire
    dbus
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 usr/bin/tennoscope $out/bin/tennoscope

    # icons (upstream ships the 256px one under a non-standard "256x256@2" dir)
    install -Dm644 usr/share/icons/hicolor/128x128/apps/tennoscope.png \
      $out/share/icons/hicolor/128x128/apps/tennoscope.png
    install -Dm644 usr/share/icons/hicolor/256x256@2/apps/tennoscope.png \
      $out/share/icons/hicolor/256x256/apps/tennoscope.png

    install -Dm644 usr/share/applications/TennoScope.desktop \
      $out/share/applications/tennoscope.desktop

    runHook postInstall
  '';

  # The overlay shells out to these at runtime
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${
        lib.makeBinPath [
          (tesseract.override { enableLanguages = [ "eng" ]; })
          xdg-utils
          xwininfo # only needed for Wine virtual-desktop mode
        ]
      }
      # Uncomment if the WebKit window renders blank or crashes:
      # --set WEBKIT_DISABLE_DMABUF_RENDERER 1
    )
  '';

  meta = {
    description = "Local-first Warframe companion: relic reward overlay and value advisor";
    homepage = "https://github.com/Deftera186/tennoscope";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "tennoscope";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}

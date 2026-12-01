{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  dpkg,
  dbus,
  libGL,
  libxkbcommon,
  systemd,
  wayland,
  xdg-utils,
  libx11,
  libxcursor,
  libxi,
  libxrender,
  libxcb,
}: let
  runtimeLibs = [
    dbus
    libGL
    libxkbcommon
    systemd
    wayland
    libx11
    libxcursor
    libxi
    libxrender
    libxcb
  ];
in
  stdenv.mkDerivation rec {
    pname = "keebart-studio";
    version = "0.11.1";

    src = fetchurl {
      url = "https://github.com/Keebart/keebart-studio-releases/releases/download/v${version}/KeebartStudio-${version}-linux-x86_64.deb";
      hash = "sha256-mfh8DhEI85dBC8zvoZIMA1udM4Y7tA15PjAGRyAlJoE=";
    };

    nativeBuildInputs = [
      autoPatchelfHook
      makeWrapper
      dpkg
    ];

    buildInputs = [
      stdenv.cc.cc.lib
      systemd
    ];

    runtimeDependencies = runtimeLibs;

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r usr/* $out/

      wrapProgram $out/bin/keebart-studio \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
        --prefix PATH : ${lib.makeBinPath [xdg-utils]}

      runHook postInstall
    '';

    meta = {
      description = "Configurator for Keebart keyboards (keymaps, lighting, macros, firmware updates)";
      homepage = "https://www.keebart.com/studio";
      license = lib.licenses.unfree;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "keebart-studio";
    };
  }

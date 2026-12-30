{pkgs, ...}: let
  deepnest = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "deepnest";
    version = "1.5.6";

    src = pkgs.fetchurl {
      url = "https://github.com/deepnest-next/deepnest/releases/download/v${finalAttrs.version}/deepnest-v${finalAttrs.version}-linux-x64.zip";
      hash = "sha256-YC5pkfLM8hquFc20pQ0PF0hLzqRcf6V5dX6vW76GcdA=";
    };

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      copyDesktopItems
      makeWrapper
      unzip
      wrapGAppsHook3
    ];

    buildInputs = with pkgs; [
      alsa-lib
      at-spi2-atk
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libgbm
      libxkbcommon
      nspr
      nss
      pango
      stdenv.cc.cc.lib
      systemd
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
    ];

    runtimeDependencies = with pkgs; [
      libGL
      systemd
      vulkan-loader
    ];

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    dontWrapGApps = true;

    installPhase = ''
      runHook preInstall

      find resources/app/node_modules/@deepnest/calculate-nfp/prebuilds \
        -mindepth 1 -maxdepth 1 ! -name linux-x64 -exec rm -r {} +
      rm -rf resources/app/node_modules/@deepnest/svg-preprocessor-linux-x64-musl
      rm chrome-sandbox

      mkdir -p $out/opt/deepnest
      cp -r . $out/opt/deepnest

      for size in 16 32 64 512; do
        install -Dm444 resources/app/icons/''${size}x''${size}.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/deepnest.png
      done

      runHook postInstall
    '';

    preFixup = ''
      makeWrapper $out/opt/deepnest/deepnest-v${finalAttrs.version} $out/bin/deepnest \
        "''${gappsWrapperArgs[@]}" \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath [pkgs.libGL pkgs.vulkan-loader]} \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}"
    '';

    desktopItems = [
      (pkgs.makeDesktopItem {
        name = "deepnest";
        desktopName = "Deepnest";
        comment = "Nesting for laser cutters and CNC machines";
        exec = "deepnest";
        icon = "deepnest";
        categories = ["Graphics" "Engineering"];
        startupWMClass = "deepnest";
      })
    ];

    meta = {
      description = "Open source nesting application for laser cutters and CNC machines";
      homepage = "https://github.com/deepnest-next/deepnest";
      license = pkgs.lib.licenses.mit;
      mainProgram = "deepnest";
      platforms = ["x86_64-linux"];
    };
  });
in {
  home.packages = [deepnest];
}

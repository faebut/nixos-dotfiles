{pkgs, ...}: let
  extraPkgs = pkgs:
    with pkgs; [
      xcb-util-cursor
      libxkbcommon
      mesa
      zstd
    ];

  pcbpa = pkgs.appimageTools.wrapType2 {
    pname = "pcbpa";
    version = "1.1.9";
    src = pkgs.requireFile {
      name = "PCBPA-1.1.9-x86_64.AppImage";
      hash = "sha256-VOhhH1ls3WogAawmeuedbEl1iVAV1dOkOfxz+zo2Cnk=";
      message = ''
        PCBPA is licensed software. Add the AppImage to the Nix store with:
          nix-store --add-fixed sha256 /path/to/PCBPA-1.1.9-x86_64.AppImage
      '';
    };
    inherit extraPkgs;
    extraInstallCommands = let
      contents = pkgs.appimageTools.extract {
        pname = "pcbpa";
        version = "1.1.9";
        src = pkgs.requireFile {
          name = "PCBPA-1.1.9-x86_64.AppImage";
          hash = "sha256-VOhhH1ls3WogAawmeuedbEl1iVAV1dOkOfxz+zo2Cnk=";
          message = ''
            PCBPA is licensed software. Add the AppImage to the Nix store with:
              nix-store --add-fixed sha256 /path/to/PCBPA-1.1.9-x86_64.AppImage
          '';
        };
      };
    in ''
      install -Dm444 ${contents}/pcbpa.desktop $out/share/applications/pcbpa.desktop
      substituteInPlace $out/share/applications/pcbpa.desktop \
        --replace-fail 'Exec=PCBPA' 'Exec=${placeholder "out"}/bin/pcbpa'
      install -Dm444 ${contents}/pcbpa.png \
        $out/share/icons/hicolor/512x512/apps/pcbpa.png
    '';
  };

  physcad = pkgs.appimageTools.wrapType2 {
    pname = "physcad";
    version = "0.9.49";
    src = pkgs.requireFile {
      name = "PhysCAD-0.9.49-x86_64.AppImage";
      hash = "sha256-B4EkpUeYza/UlMVHW3CSbh66inlWfveBP+4/YukjNfc=";
      message = ''
        PhysCAD is licensed software. Add the AppImage to the Nix store with:
          nix-store --add-fixed sha256 /path/to/PhysCAD-0.9.49-x86_64.AppImage
      '';
    };
    inherit extraPkgs;
    extraInstallCommands = let
      contents = pkgs.appimageTools.extract {
        pname = "physcad";
        version = "0.9.49";
        src = pkgs.requireFile {
          name = "PhysCAD-0.9.49-x86_64.AppImage";
          hash = "sha256-B4EkpUeYza/UlMVHW3CSbh66inlWfveBP+4/YukjNfc=";
          message = ''
            PhysCAD is licensed software. Add the AppImage to the Nix store with:
              nix-store --add-fixed sha256 /path/to/PhysCAD-0.9.49-x86_64.AppImage
          '';
        };
      };
    in ''
      install -Dm444 ${contents}/physcad.desktop $out/share/applications/physcad.desktop
      substituteInPlace $out/share/applications/physcad.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=${placeholder "out"}/bin/physcad'
      install -Dm444 ${contents}/physcad.png \
        $out/share/icons/hicolor/512x512/apps/physcad.png
    '';
  };
in {
  home.packages = [pcbpa physcad];
}

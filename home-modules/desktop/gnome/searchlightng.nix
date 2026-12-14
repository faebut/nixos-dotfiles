{
  lib,
  stdenv,
  fetchgit,
  glib,
}:
stdenv.mkDerivation {
  pname = "gnome-shell-extension-searchlightng";
  version = "unstable-2026-10-27";

  src = fetchgit {
    url = "https://git.salix.host/salix/searchlightng.git";
    rev = "08d3e7c1ac5f95cb27c2cbbd202286c25fd5dbd5";
    hash = "sha256-LT2bfLqnNsEbtZhJPf+RefdtvfnIiabssmOFciU48W0=";
  };

  nativeBuildInputs = [ glib ];

  buildPhase = ''
    runHook preBuild
    glib-compile-schemas schemas
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/gnome-shell/extensions/search-light-ng@salix.host
    cp -r \
      LICENSE \
      *.js \
      metadata.json \
      stylesheet.css \
      ui \
      preferences \
      effects \
      schemas \
      $out/share/gnome-shell/extensions/search-light-ng@salix.host/
    runHook postInstall
  '';

  meta = {
    description = "Take the apps search out of GNOME overview (SearchLightNG fork)";
    homepage = "https://git.salix.host/salix/searchlightng";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}

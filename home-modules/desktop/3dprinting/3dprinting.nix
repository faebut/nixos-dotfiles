{pkgs, unstablePkgs, ...}: {
  home.packages = [
    pkgs.orca-slicer
    unstablePkgs.lycheeslicer
  ];

  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/lycheeslicer" = ["Lychee Slicer.desktop"];
  };
}

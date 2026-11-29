{
  config,
  pkgs,
  unstablePkgs,
  lib,
  inputs,
  ...
}: {
  home.username = "faebut";
  home.homeDirectory = "/home/faebut";
  home.stateVersion = "25.11";
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
  };

  home.sessionPath = ["$HOME/.config/emacs/bin"];

  home.sessionVariables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";
    LIBVIRT_DEFAULT_URI = "qemu:///system";
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    MANROFFOPT = "-c";
    XDG_DATA_DIRS = "$XDG_DATA_DIRS:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share";
  };

  programs.gpg = {
    enable = true;
  };

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    enableZshIntegration = true;
    pinentry.package = pkgs.pinentry-gnome3;
  };

  fonts.fontconfig.enable = true;

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # GPG agent environment variables - moved here from sessionVariables (needed to fix login error!)
    initContent = ''
      export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)";
    '';

    shellAliases = {
      nrs = "nixos-rebuild switch --flake ~/.nixos-dotfiles# --sudo";
      gpgrestart = "gpgconf --kill gpg-agent";
      gitlog = "git log --graph --all --decorate";
      gocoverage = "go test -coverprofile=.cover.out && go tool cover -html=.cover.out -o coverage.html && zen coverage.html && sleep 1 && rm .cover.out coverage.html";
      cat = "bat";
    };

    history = {
      size = 10000;
      path = "${config.xdg.dataHome}/zsh/history";
    };
  };

  programs.lsd = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "base16-256";
      style = "numbers,changes,header";
      italic-text = "always";
      pager = "less -FR";
      map-syntax = [
        "*.conf:INI"
        ".ignore:Git Ignore"
        "flake.lock:JSON"
      ];
    };
    extraPackages = with pkgs.bat-extras; [
      batman
      batgrep
      batdiff
      batwatch
    ];
    themes = {
      tokyonight_night = {
        src = pkgs.vimPlugins.tokyonight-nvim.src;
        file = "extras/sublime/tokyonight_night.tmTheme";
      };
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = ["--cmd cd"];
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.go = {
    enable = true;
    env = {
      GOPATH = ["${config.home.homeDirectory}/.go"];
      GOPRIVATE = ["github.com/faebut/*"];
    };
  };

  home.packages = with pkgs;
    [
      # terminal
      kitty

      # archives
      zip
      xz
      unzip
      p7zip

      # utils
      ripgrep # recursively searches directories for a regex pattern
      jq # A lightweight and flexible command-line JSON processor
      fzf # A command-line fuzzy finder
      libqalculate # qalc
      qalculate-gtk # calculator gui app

      # Treesitter CLI for nvim parser compilation
      tree-sitter

      # networking tools
      mtr # A network diagnostic tool
      socat # replacement of openbsd-netcat
      nmap # A utility for network discovery and security auditing
      ipcalc # it is a calculator for the IPv4/v6 addresses

      # misc
      file
      which
      tree
      gnutar
      gawk
      zstd
      gnupg

      # window manager
      rofi
      hyprpaper
      pamixer # control volume/faebut/nix-secrets/src/branch/main/
      libnotify # send desktop notifications

      # productivity
      glow # markdown previewer in terminal

      btop # replacement of htop/nmon

      # system tools
      lm_sensors # for `sensors` command
      pciutils # lspci
      usbutils # lsusb
      networkmanagerapplet

      # devtools
      posting # API client
      gh # github client
      air # live go updating
      tmuxifier # tmux session management

      # auth
      gcr
      age-plugin-yubikey

      # proglang
      nodejs
      gopls # golang
      gofumpt # go formatter
      goimports-reviser # go import reviser
      templ # go templating
      cargo # rust package manager
      rustc # rust compiler
      (python3.withPackages (python-pkgs:
        with python-pkgs; [
          pandas
          requests
        ]))

      # language-servers for nvim
      nixd # nix language server, not installed in nvim
      nil # nix language server (lsp-mode compatible)
      lua-language-server # lua language server
      stylua # lua formatter
      alejandra # lua formatter
      # nixfmt-rfc-style # nix formatter
      postgres-language-server # postgres language server
      sqls # sql language server
      pgformatter # sql formatter
      htmx-lsp # htmx language server
      prettier # js/ts/css/html formatter
      pyright # python language server
      rust-analyzer # rust language server
      typescript-language-server # typescript/javascript
      vscode-langservers-extracted # html, css, json, eslint
      tailwindcss-language-server # tailwindcss
      bash-language-server # bash
      yaml-language-server # yaml
      dockerfile-language-server # dockerfile

      # graphical tools
      nautilus
      file-roller
    ]
    # add unstable packages
    ++ (with unstablePkgs; [
      # crush
      waybar
      pdfcraft
      vectorcraft
      photocraft
    ])
    ++ [
      inputs.designcraft.packages.${pkgs.stdenv.hostPlatform.system}.designcraft
    ];

  # basic configuration of git, please change to your own
  programs.git = {
    enable = true;
    signing = {
      key = "74E8953715B50171";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "faebut";
        email = "51710667+faebut@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      gpg.program = "gpg";
      tag.gpgSign = true;
      url."git@github.com:".insteadOf = "https://github.com/";
      advice.addIgnoredFile = false;
    };
  };

  programs.lazygit = {
    enable = true;
    settings.enableZshIntegration = true;
  };

  # starship - an customizable prompt for any shell
  programs.starship = {
    enable = true;
    settings = {
      aws.disabled = true;
      gcloud.disabled = true;
    };
  };

  # hyprland

  # GTK theme and icons configured per-desktop in desktop/hyprland or desktop/gnome

  home.pointerCursor = {
    name = "Hackneyed";
    package = pkgs.hackneyed;
    size = 48;
    hyprcursor = {
      enable = true;
      size = 48;
    };
    gtk.enable = true;
  };

  services.protonmail-bridge.enable = true;

  home.file.".config/kitty".source = ../config/kitty;

  # Neovim config - symlink individual files/dirs, excluding lazy-lock.json so each host maintains its own
  home.file.".config/nvim/init.lua".source = ../config/nvim/init.lua;
  home.file.".config/nvim/lua".source = ../config/nvim/lua;
  home.file.".config/nvim/after".source = ../config/nvim/after;
  home.file.".config/nvim/ftdetect".source = ../config/nvim/ftdetect;
  home.file.".config/nvim/snippets".source = ../config/nvim/snippets;

  # Nix store files all have mtime 1970, so Neovim's bytecode cache can serve stale code after a rebuild
  home.activation.clearNvimLuaCache = config.lib.dag.entryAfter ["linkGeneration"] ''
    $DRY_RUN_CMD rm -rf "${config.home.homeDirectory}/.cache/nvim/luac"
  '';

  home.file.".config/waybar".source = ../config/waybar;
  # home.file.".config/swaync".source = ../config/swaync;
  home.file.".config/rofi".source = ../config/rofi;
  home.file.".config/btop".source = ../config/btop;

  # GTK bookmarks (Nautilus sidebar) - base bookmarks
  # Note: smb-share.nix will append to this if SMB is configured
  home.file.".config/gtk-3.0/bookmarks-base".text = ''
    file://${config.home.homeDirectory}/Downloads
  '';
}

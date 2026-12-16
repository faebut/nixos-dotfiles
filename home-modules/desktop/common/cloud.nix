{
  inputs,
  config,
  pkgs,
  ...
}:
let
  secretspath = toString inputs.nix-secrets;

  filenMountScript = pkgs.writeShellScript "filen-rclone-mount" ''
    EMAIL=$(cat ${config.sops.secrets.filen-email.path})
    PASSWORD=$(cat ${config.sops.secrets.filen-password.path})
    API_KEY=$(cat ${config.sops.secrets.filen-api-key.path})

    OBS_PASSWORD=$(${pkgs.rclone}/bin/rclone obscure "$PASSWORD")
    OBS_API_KEY=$(${pkgs.rclone}/bin/rclone obscure "$API_KEY")

    export RCLONE_CONFIG_FILEN_TYPE=filen
    export RCLONE_CONFIG_FILEN_EMAIL="$EMAIL"
    export RCLONE_CONFIG_FILEN_PASSWORD="$OBS_PASSWORD"
    export RCLONE_CONFIG_FILEN_API_KEY="$OBS_API_KEY"

    exec ${pkgs.rclone}/bin/rclone mount filen: "$HOME/Cloud/Filen" \
      --vfs-cache-mode=full \
      --vfs-cache-max-size=50G \
      --vfs-cache-max-age=720h \
      --vfs-cache-min-free-space=5G \
      --dir-cache-time=10m \
      --poll-interval=1m \
      --vfs-read-chunk-size=64M \
      --vfs-read-chunk-size-limit=0 \
      --vfs-fast-fingerprint \
      --vfs-write-back=5s \
      --transfers=16 \
      --buffer-size=64M \
      --allow-other \
      --default-permissions
  '';

  protonMountScript = pkgs.writeShellScript "proton-rclone-mount" ''
    USERNAME=$(cat ${config.sops.secrets.proton-username.path})
    PASSWORD=$(cat ${config.sops.secrets.proton-password.path})

    OBS_PASSWORD=$(${pkgs.rclone}/bin/rclone obscure "$PASSWORD")

    export RCLONE_CONFIG_PROTON_TYPE=protondrive
    export RCLONE_CONFIG_PROTON_USERNAME="$USERNAME"
    export RCLONE_CONFIG_PROTON_PASSWORD="$OBS_PASSWORD"
    export RCLONE_CONFIG_PROTON_ENABLE_CACHING=false

    exec ${pkgs.rclone}/bin/rclone mount proton: "$HOME/Cloud/Proton" \
      --vfs-cache-mode=full \
      --vfs-cache-max-size=50G \
      --vfs-cache-max-age=720h \
      --vfs-cache-min-free-space=5G \
      --dir-cache-time=10m \
      --poll-interval=1m \
      --vfs-read-chunk-size=64M \
      --vfs-read-chunk-size-limit=0 \
      --vfs-fast-fingerprint \
      --vfs-write-back=5s \
      --transfers=16 \
      --buffer-size=64M \
      --allow-other \
      --default-permissions
  '';
in
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  sops = {
    defaultSopsFile = "${secretspath}/secrets.yaml";
    defaultSopsFormat = "yaml";
    validateSopsFiles = false;

    age = {
      keyFile = "/home/faebut/.config/sops/age/keys.txt";
    };

    secrets = {
      filen-email = { };
      filen-password = { };
      filen-api-key = { };
      proton-username = { };
      proton-password = { };
    };
  };

  systemd.user.services.filen-mount = {
    Unit = {
      Description = "Filen cloud storage mount via rclone";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStartPre = [
        "${pkgs.coreutils}/bin/mkdir -p %h/Cloud/Filen"
        "${pkgs.coreutils}/bin/rm -f %h/Cloud/Filen/.keep"
      ];
      ExecStart = "${filenMountScript}";
      ExecStop = "${pkgs.util-linux}/bin/fusermount -uz %h/Cloud/Filen";
      Restart = "on-failure";
      RestartSec = "30s";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  systemd.user.services.proton-mount = {
    Unit = {
      Description = "Proton Drive mount via rclone";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStartPre = [
        "${pkgs.coreutils}/bin/mkdir -p %h/Cloud/Proton"
      ];
      ExecStart = "${protonMountScript}";
      ExecStop = "${pkgs.util-linux}/bin/fusermount -uz %h/Cloud/Proton";
      Restart = "on-failure";
      RestartSec = "30s";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}

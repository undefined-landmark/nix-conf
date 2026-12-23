{
  inputs,
  config,
  pkgsUnstable,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.default
    ../../modules/system
    ./extra-hardware-configuration.nix
    ./hardware-configuration.nix
    ./networking.nix
  ];

  config = {
    services = {
      zfs.autoScrub.enable = true;
      udisks2.enable = true;
    };

    home-manager = {
      extraSpecialArgs = { inherit inputs pkgsUnstable; };
      users = {
        "bas" = import ./home.nix;
      };
    };

    users.users.ayu = {
      isNormalUser = true;
      description = "ayu";
    };

    mySys = {
      enable = true;
      sops.enable = true;
      general.enable = true;
      bootloader-swap.enable = true;
      restic = {
        enable = true;
        hostname = config.networking.hostName;
      };
    };

    myServer = {
      enable = true;
      ssh.enable = true;
      postgresqlBackup.enable = true;
      remote-unlock.enable = true;
    };

    myServices = {
      enable = true;
      baseDomain = config.my-secrets.private.vars.domain;
      arr.enable = true;
      calibre-server.enable = true;
      cross-seed.enable = true;
      grafana.enable = true;
      homepage.enable = true;
      immich.enable = false;
      jellyfin.enable = true;
      nemorosa.enable = false;
      paperless.enable = true;
      prometheus.enable = true;
      qbittorrent.enable = true;
      qui.enable = true;
      resticServer = {
        enable = true;
        dataDir = "/zbig/main/restic-server";
        subdomain = "restic-west";
      };
      samba.enable = true;
      seerr.enable = true;
      tandoor.enable = true;
      traefik.enable = true;
    };
  };
}

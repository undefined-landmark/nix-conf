{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mySys.samba-mounts;
in
{
  options.mySys.samba-mounts = {
    enable = lib.mkEnableOption "Setup samba-mounts";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets = {
      ecobox-smb_bas-creds = { };
      ecobox-smb_ayu-creds = { };
    };

    environment.systemPackages = [ pkgs.cifs-utils ];

    fileSystems =
      let
        genericSambaSettings = {
          fsType = "cifs";
          options = [
            "credentials=${config.sops.secrets.ecobox-smb_bas-creds.path}"
            "x-systemd.automount"
            "nofail"
            "uid=bas"
            "gid=users"
            "dir_mode=0700"
          ];
        };
      in
      {
        "/mnt/ecobox/nvme" = genericSambaSettings // {
          device = "//${config.my-secrets.private.vars.smb-ip}/nvme";
        };
        "/mnt/ecobox/home" = genericSambaSettings // {
          device = "//${config.my-secrets.private.vars.smb-ip}/home";
        };
        "/mnt/ecobox/torrent" = genericSambaSettings // {
          device = "//${config.my-secrets.private.vars.smb-ip}/torrent";
        };
        "/mnt/ayuhdd" = {
          fsType = "cifs";
          options = [
            "credentials=${config.sops.secrets.ecobox-smb_ayu-creds.path}"
            "x-systemd.automount"
            "nofail"
            "uid=ayu"
            "gid=users"
            "dir_mode=0700"
          ];
          device = "//${config.my-secrets.private.vars.smb-ip}/ayuhdd";
        };
      };
  };
}

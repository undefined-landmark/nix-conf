{
  lib,
  config,
  ...
}:
let
  cfg = config.myServer.networkd;
in
{
  options.myServer.networkd.enable = lib.mkEnableOption "Setup networkd";

  config = lib.mkIf cfg.enable {
    systemd.network = {
      enable = true;
      networks = {
        "10-eno1" = {
          matchConfig.Name = "eno1";
          networkConfig.DHCP = "yes";
          linkConfig.RequiredForOnline = "routable";
        };
      };
    };
  };
}

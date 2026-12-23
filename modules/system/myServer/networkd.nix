{
  lib,
  config,
  ...
}:
let
  cfg = config.myServer.networkd;
  wgFwMark = 34952;
  wgTable = 1000;
  secretPermissions = {
    owner = "systemd-network";
    group = "systemd-network";
  };
in
{
  options.myServer.networkd.enable = lib.mkEnableOption "Setup networkd";

  config = lib.mkIf cfg.enable {
    sops.secrets = {
      wg-protonfw_priv-key = secretPermissions;
      wg-east_priv-key = secretPermissions;
      wg-east_pre-shared-key = secretPermissions;
    };

    # Default is true, which can conflict with networkd
    networking.useDHCP = false;

    systemd.network = {
      enable = true;
      networks = {
        # Main LAN connection
        "10-eno1" = {
          matchConfig.Name = "eno1";
          networkConfig.DHCP = "yes";
          linkConfig.RequiredForOnline = "routable";
        };
        "50-protonfw" = {
          matchConfig.Name = "protonfw";
          networkConfig = {
            Address = [ "10.2.0.2/32" ];
            DNS = [ "10.2.0.1" ];
            DNSDefaultRoute = true;
            Domains = [ "~." ];
          };
          routingPolicyRules = [
            # Route all non marked traffic through wireguard table
            {
              Family = "both";
              FirewallMark = wgFwMark;
              InvertRule = true;
              Table = wgTable;
              Priority = 10;
            }
            # Exempt wireguard endpoint
            {
              To = "${config.my-secrets.private.vars.protonVpnEndpointIp}/32";
              Priority = 5;
            }
            # Exempt LAN addresses
            {
              To = "192.168.2.0/24";
              Priority = 9;
            }
            {
              To = "192.168.50.0/24";
              Priority = 9;
            }
          ];
        };
        # Matching netdev settings make it so that routes are automatically
        # created for allowed ip's
        "50-east" = {
          matchConfig.Name = "east";
          networkConfig = {
            Address = [ "10.13.13.3/32" ];
          };
        };
      };
      netdevs = {
        "99-protonfw" = {
          netdevConfig = {
            Name = "protonfw";
            Kind = "wireguard";
            Description = "WireGuard tunnel to proton with port forward";
          };
          wireguardConfig = {
            ListenPort = 51902;
            PrivateKeyFile = config.sops.secrets.wg-protonfw_priv-key.path;
            FirewallMark = wgFwMark;
          };
          wireguardPeers = [
            {
              PublicKey = config.my-secrets.private.vars.protonVpnPublicKey;
              AllowedIPs = [
                "0.0.0.0/0"
                "::/0"
              ];
              Endpoint = "${config.my-secrets.private.vars.protonVpnEndpointIp}:51820";
              RouteTable = wgTable;
            }
          ];
        };
        "99-east" = {
          netdevConfig = {
            Name = "east";
            Kind = "wireguard";
            Description = "WireGuard tunnel to east location";
          };
          wireguardConfig = {
            ListenPort = 51903;
            PrivateKeyFile = config.sops.secrets.wg-east_priv-key.path;
            RouteTable = "main";
          };
          wireguardPeers = [
            {
              PublicKey = config.my-secrets.private.vars.eastVpnPublicKey;
              PresharedKeyFile = config.sops.secrets.wg-east_pre-shared-key.path;
              AllowedIPs = [ "192.168.50.0/24" ];
              Endpoint = "${config.my-secrets.private.vars.eastVpnEndpoint}:51820";
            }
          ];
        };
      };
    };

    # Proton VPN allows port forwarding on a random port within a certain range
    networking.firewall.interfaces.protonfw = {
      allowedUDPPortRanges = [
        {
          from = 32768;
          to = 65535;
        }
      ];
      allowedTCPPortRanges = [
        {
          from = 32768;
          to = 65535;
        }
      ];
    };
  };
}

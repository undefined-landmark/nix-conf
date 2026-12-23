{
  lib,
  config,
  ...
}:
let
  cfg = config.myServices.arr;
  mediagroup = config.myServices.mediagroup;
in
{
  options.myServices.arr.enable = lib.mkEnableOption "Arr setup";

  config = lib.mkIf cfg.enable {
    sops.secrets = {
      radarr-api_key = { };
      sonarr-api_key = { };
    };

    services = {
      prowlarr.enable = true;
      sonarr = {
        enable = true;
        group = mediagroup;
      };
      radarr = {
        enable = true;
        group = mediagroup;
      };
      recyclarr = {
        enable = true;
        configuration = {
          radarr = config.my-secrets.private.vars.radarrConfig;
          sonarr = config.my-secrets.private.vars.sonarrConfig;
        };
      };
      seerr.enable = true;
    };

    myServices.traefik.params =
      (map
        (name: {
          subdomain = "${name}";
          port = toString config.services."${name}".settings.server.port;
        })
        [
          "prowlarr"
          "sonarr"
          "radarr"
        ]
      )
      ++ [
        {
          subdomain = "seerr";
          port = toString config.services.seerr.port;
        }
      ];
  };
}

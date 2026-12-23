{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  cfg = config.myHome.pkgs-cli.workstation;
in
{
  options.myHome.pkgs-cli.workstation = {
    enable = lib.mkEnableOption "cli applications for workstation (settings)";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets = {
      yubikey1_priv = { };
      yubikey2_priv = { };
      ssh_hosts = { };
      ansible_portable_vault = { };
    };

    home.packages = [
      pkgs.R
      pkgs.ansible
      pkgs.distrobox
      pkgs.flac
      pkgs.mediainfo
      pkgs.nixpkgs-review
      pkgs.pandoc
      pkgs.python313
      pkgs.smartmontools
      pkgs.unzip
      pkgs.zip
      pkgsUnstable.claude-code
    ];

    programs = {
      mpv.enable = true;
      gh.enable = true;
      direnv = {
        enable = true;
        nix-direnv.enable = true;
        enableBashIntegration = true;
      };
      ssh = {
        enable = true;
        settings = {
          "Host 192.168.*" = {
            identityFile = [
              config.sops.secrets.yubikey2_priv.path
              config.sops.secrets.yubikey1_priv.path
            ];
            UpdateHostKeys = "no";
          };
          "Host aur.archlinux.org" = {
            identityFile = [
              config.sops.secrets.yubikey2_priv.path
              config.sops.secrets.yubikey1_priv.path
            ];
          };
          "Host *" = {
            forwardAgent = false;
            addKeysToAgent = "no";
            CanonicalizeHostname = "yes";
          };
        };
        includes = [ config.sops.secrets.ssh_hosts.path ];
        enableDefaultConfig = false;
      };
    };

    xdg = {
      userDirs = {
        enable = true;
        createDirectories = true;
        extraConfig.MISC = "${config.home.homeDirectory}/git";
        setSessionVariables = false;
      };
      configFile.ansible-cfg = {
        target = "../.ansible.cfg";
        text = ''
          [defaults]
          vault_password_file = ${config.sops.secrets.ansible_portable_vault.path}
        '';
      };
    };

    services.ssh-agent.enable = true;
  };
}

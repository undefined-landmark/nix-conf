{
  lib,
  config,
  inputs,
  ...
}:
let
  cfg = config.mySys;
in
{
  imports = [
    ./bootloader-swap.nix
    ./general.nix
    ./kde.nix
    ./nvidia.nix
    ./openvpn.nix
    ./restic.nix
    ./samba-mounts.nix
    ./sops.nix
    ./stylix.nix
    ./virtualisation.nix
    ./wg-quick.nix
    inputs.my-secrets.privateVars
  ];

  options.mySys = {
    enable = lib.mkEnableOption "Custom system modules";
  };

  config = lib.mkIf cfg.enable {
    my-secrets.private.enable = true;
  };
}

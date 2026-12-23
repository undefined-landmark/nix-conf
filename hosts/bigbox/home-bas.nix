{
  inputs,
  osConfig,
  pkgs,
  ...
}:
{
  imports = [
    inputs.my-secrets.uploadTools
    ../../modules/home
  ];

  myHome = {
    enable = true;
    user = "bas";
    bas.enable = true;
    sops.enable = true;
    general.enable = true;
    pkgs-cli = {
      enable = true;
      workstation.enable = true;
    };
    pkgs-gui.enable = true;
  };

  my-secrets.uploadTools = {
    enable = true;
    full = true;
  };

  home.packages = [
    (pkgs.retroarch.withCores (cores: [
      cores.swanstation
    ]))
  ];

  programs.lutris = {
    enable = true;
    steamPackage = osConfig.programs.steam.package;
    protonPackages = [ pkgs.proton-ge-bin ];
  };
}

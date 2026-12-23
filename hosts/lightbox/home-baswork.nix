{ ... }:
{
  imports = [
    ../../modules/home
  ];

  myHome = {
    enable = true;
    user = "baswork";
    sops.enable = true;
    general.enable = true;
    pkgs-cli = {
      enable = true;
      workstation.enable = true;
    };
    pkgs-gui.enable = true;
  };
}

{
  lib,
  pkgs,
  inputs,
  config,
  ...
}:
let
  cfg = config.camms.programs;
in
with lib;
{
  options.camms.programs.enable = mkEnableOption "programs";

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      czkawka
      discord
      # jellyfin-media-player
      libreoffice
      kdePackages.okular
      prismlauncher
      wineWow64Packages.stable
    ];

    programs = {
      kitty.enable = true;
      zathura.enable = true;
    };

    services = {
      easyeffects.enable = true;
      syncthing.enable = true;
    };
  };
}

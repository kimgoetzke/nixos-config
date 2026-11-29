{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.ladybird;
in {
  options.ladybird = {
    enable = lib.mkEnableOption "Enable the Ladybird browser";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      ladybird
    ];
  };
}

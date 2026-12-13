{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.herdr;
  defaultConfig = ./../../assets/configs/herdr/config.toml;
in {
  options.herdr.enable = lib.mkEnableOption "Herdr";

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.herdr];

    home.activation.herdrBootstrapConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
      herdrConfigFile=${lib.escapeShellArg "${config.xdg.configHome}/herdr/config.toml"}

      if [ ! -e "$herdrConfigFile" ] && [ ! -L "$herdrConfigFile" ]; then
        run ${pkgs.coreutils}/bin/install -Dm644 ${defaultConfig} "$herdrConfigFile"
      fi
    '';
  };
}

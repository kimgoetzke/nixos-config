{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.herdr;
  bootstrapConfig = file: ''
    herdrConfigFile=${lib.escapeShellArg "${config.xdg.configHome}/${file}"}
    if [ ! -e "$herdrConfigFile" ] && [ ! -L "$herdrConfigFile" ]; then
      run ${pkgs.coreutils}/bin/install -Dm644 ${./../../assets/configs/${file}} "$herdrConfigFile"
    fi
  '';
in {
  options.herdr.enable = lib.mkEnableOption "Herdr";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.herdr
      pkgs.herdr-desktop
    ];

    home.activation.herdrBootstrapConfig = lib.hm.dag.entryAfter ["writeBoundary"] (
      lib.concatMapStrings bootstrapConfig [
        "herdr/config.toml"
        "herdr-app/themes/stylix.json"
        "herdr-app/mods/prefix/mod.json"
        "herdr-app/mods/prefix/main.js"
        "herdr-app/settings.json"
        "herdr-app/keys.json"
      ]
    );
  };
}

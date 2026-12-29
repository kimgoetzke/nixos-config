{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.herdr;
  powerTools = pkgs.fetchFromGitHub {
    owner = "stefanoginella";
    repo = "herdr-powertools";
    rev = "044d10d6dd30eca6675072d926757368a66eaf01";
    hash = "sha256-QZZuuxEHmDMpMtd8P7h5Uaxylr2q4YUoDDPlktpupEM=";
  };
  desktopDefaults = ./../../assets/configs/herdr-app;
in {
  options.herdr.enable = lib.mkEnableOption "Herdr";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.herdr
      pkgs.herdr-desktop
    ];

    home.activation.herdrBootstrapConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
      installHerdrDefault() {
        local target=${lib.escapeShellArg config.xdg.configHome}/"$2"
        if [ ! -e "$target" ] && [ ! -L "$target" ]; then
          run ${pkgs.coreutils}/bin/install -Dm644 "$1" "$target"
        fi
      }

      installHerdrDefault ${./../../assets/configs/herdr/config.toml} herdr/config.toml

      for mod in git-diff git-panel; do
        for file in ${powerTools}/packages/"$mod"/mods/"$mod"/{mod.json,*.js,*.svg}; do
          installHerdrDefault "$file" "herdr-app/mods/$mod/''${file##*/}"
        done
      done

      for file in themes/stylix.json mods/prefix/{mod.json,main.js} layouts/git-review.json settings.json keys.json shared.json; do
        installHerdrDefault ${desktopDefaults}/"$file" "herdr-app/$file"
      done
    '';
  };
}

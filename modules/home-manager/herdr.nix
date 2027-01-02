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
      pkgs.herdr-core
      pkgs.imagemagick # File editor image previews
      pkgs.python3 # File editor HTML previews
    ];

    home.activation.herdrBootstrapConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
      installHerdrDefault() {
        local target=${lib.escapeShellArg config.xdg.configHome}/"$2"
        if [ ! -e "$target" ] && [ ! -L "$target" ]; then
          run ${pkgs.coreutils}/bin/install -Dm644 "$1" "$target"
        fi
      }

      installHerdrDefault ${./../../assets/configs/herdr/config.toml} herdr/config.toml

      # Include File Explorer's nested icons and keep installed mods editable.
      run ${pkgs.rsync}/bin/rsync --recursive --mkpath --ignore-existing \
        --chmod=Du+w,Fu+w --exclude='*.test.mjs' --exclude='icons/build.py' \
        ${powerTools}/packages/{git-diff,git-panel,file-editor,file-explorer}/mods/* \
        ${lib.escapeShellArg "${config.xdg.configHome}/herdr-app/mods/"}

      for file in themes/stylix.json mods/prefix/{mod.json,main.js} layouts/custom.json settings.json keys.json shared.json; do
        installHerdrDefault ${desktopDefaults}/"$file" "herdr-app/$file"
      done
    '';
  };
}

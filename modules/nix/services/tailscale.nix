{
  config,
  lib,
  ...
}: {
  services.tailscale = lib.mkIf config.nzxt.enable {
    enable = true;
    extraSetFlags = ["--ssh"];
  };
}

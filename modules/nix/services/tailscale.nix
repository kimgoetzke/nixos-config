{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkIf config.nzxt.enable {
    services.tailscale = {
      enable = true;
      # Tailscale persists SSH preferences, but transient timers disappear at boot.
      extraSetFlags = ["--ssh=false"];
    };

    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "tailscale-ssh";
        runtimeInputs = [pkgs.coreutils pkgs.systemd config.services.tailscale.package];
        text = ''
          unit=tailscale-ssh-off
          disable() {
            tailscale set --ssh=false
            if systemctl is-active --quiet "$unit.timer"; then
              systemctl stop "$unit.timer"
            fi
          }

          case "''${1:-}" in
            on)
              duration=''${2-1h}
              if (( $# > 2 )) || [[ ! $duration =~ ^([1-9][0-9]{0,3})(m|h)$ ]]; then
                echo "Usage: tson [duration], e.g. tson 30m or tson 8h" >&2
                exit 2
              fi
              minutes=''${BASH_REMATCH[1]}
              if [[ $duration == *h ]]; then
                minutes=$((minutes * 60))
              fi
              if systemctl is-active --quiet "$unit.timer"; then
                echo "SSH timer already active. Run tsoff before starting a new one." >&2
                exit 1
              fi

              # Arm expiry first. A wall-clock deadline counts time spent suspended.
              deadline=$(($(date +%s) + minutes * 60))
              systemd-run --quiet --collect --unit="$unit" \
                --on-calendar="@$deadline" --timer-property=AccuracySec=1s \
                --timer-property=RemainAfterElapse=no \
                --property=Restart=on-failure --property=RestartSec=10s \
                /run/current-system/sw/bin/tailscale set --ssh=false
              if ! tailscale set --ssh=true || ! systemctl is-active --quiet "$unit.timer"; then
                echo "Could not enable timed SSH access. Disabling SSH." >&2
                disable
                exit 1
              fi
              echo "Tailscale SSH enabled until $(date -d "@$deadline")."
              ;;
            off) disable ;;
            status)
              tailscale debug prefs | ${lib.getExe pkgs.jq} '.RunSSH'
              systemctl list-timers --no-pager --no-legend "$unit.timer"
              ;;
            *)
              echo "Usage: tailscale-ssh {on [duration]|off|status}" >&2
              exit 2
              ;;
          esac
        '';
      })
    ];
  };
}

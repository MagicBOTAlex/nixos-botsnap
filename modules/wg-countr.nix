# wg-countr: the home WireGuard network (hub: botserver, 198.222.0.1, UDP 51100;
# hub config in nixos-server modules/countr-wg.nix). botsnap is 198.222.0.8.
#
# The endpoint is the public address, not the LAN one the desktop uses, so the
# tunnel also comes up away from home and the laptop stays reachable at
# 198.222.0.8. The private key is not in the repo: it was generated on the laptop
# in /wireguard/wg-countr-privatekey (root, 0600), like on the other peers.
# Public key: N1+F1Hy8FmRG9Aoq88PnleqR+L69K2lk3vv+DJ4U6R4=
{ config, ... }:
{
  config.nixos.modules.botsnap = { pkgs, ... }: {
    # Watchdog: if there has been no handshake with botserver for 3 minutes, restart the
    # interface. WireGuard normally recovers by itself, but on 2026-12-06, after switching
    # between WireGuard connections, the laptop kept sending from a socket whose NAT
    # mapping no longer reached the hub, and only a restart (new source port) fixed it.
    # The keepalive is 25 s, so a working tunnel handshakes at least every ~2 minutes.
    systemd.services.wg-countr-watchdog = {
      description = "Restart wg-countr when its handshake goes stale";
      after = [ "wireguard-wg-countr.service" ];
      serviceConfig.Type = "oneshot";
      path = [ pkgs.wireguard-tools pkgs.systemd pkgs.coreutils pkgs.gawk ];
      script = ''
        systemctl -q is-active wireguard-wg-countr || exit 0
        last=$(wg show wg-countr latest-handshakes | awk '{print $2}' | sort -n | tail -1)
        now=$(date +%s)
        if [ -z "$last" ] || [ "$last" = 0 ] || [ $((now - last)) -gt 180 ]; then
          echo "no handshake for $((now - ''${last:-0}))s, restarting wg-countr"
          systemctl restart wireguard-wg-countr
        fi
      '';
    };
    systemd.timers.wg-countr-watchdog = {
      wantedBy = [ "timers.target" ];
      timerConfig = { OnBootSec = "3min"; OnUnitActiveSec = "1min"; };
    };

    networking.wireguard.interfaces.wg-countr = {
      ips = [ "198.222.0.8/24" ];
      privateKeyFile = "/wireguard/wg-countr-privatekey";
      # Re-resolve deprived.dev every 25 s. At boot the tunnel starts before Wi-Fi is up,
      # the name does not resolve, and with a long interval the laptop stayed unreachable
      # for up to that long (300 s before 2026-12-06). This also follows home IP changes.
      dynamicEndpointRefreshSeconds = 25;
      peers = [
        {
          # botserver
          publicKey = "smhjztUH9NA+Nal+YHrmDQVgOtN01EPhASvgPlkQmRc=";
          endpoint = "deprived.dev:51100";
          allowedIPs = [ "198.222.0.0/24" ];
          persistentKeepalive = 25;
        }
      ];
    };
  };
}

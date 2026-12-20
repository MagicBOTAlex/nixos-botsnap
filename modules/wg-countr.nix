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
  config.nixos.modules.botsnap = {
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

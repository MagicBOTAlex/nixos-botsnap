# AI Usage: Plasma 6 panel widget + D-Bus daemon showing Claude Code and
# Codex subscription usage (github.com/platforges/plasmoid-aiusage).
# The daemon reads ~/.claude/.credentials.json read-only; Codex is optional
# and off until configured in the widget.
{ inputs, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      # Upstream go.mod requires Go 1.27.4; the pinned nixpkgs has 1.27.1,
      # so build with nixpkgs-unstable's Go while keeping the stable stdenv.
      aiUsage = (pkgs.buildGoLatestModule.override {
        go = pkgs.unstable.go;
      }) {
        pname = "plasmoid-aiusage";
        version = "0.2.0";
        src = pkgs.fetchFromGitHub {
          owner = "platforges";
          repo = "plasmoid-aiusage";
          tag = "v0.2.0";
          hash = "sha256-Q5ZI9ikQV+DF6Rc1pvlOYCHLorczvxuQJRb5LizXoPo=";
        };
        vendorHash = "sha256-WJSLegJPmIMYWagbaSNpDoxASqC7AaWtkJQiOnajdsU=";
        ldflags = [
          "-s"
          "-w"
          "-X"
          "github.com/platforges/plasmoid-aiusage/internal/version.Version=v0.2.0"
        ];
        doCheck = false;
        postInstall = ''
          # Plasma finds the applet through XDG_DATA_DIRS; no per-user
          # kpackagetool6 install is needed.
          applet=$out/share/plasma/plasmoids/io.github.platforges.aiusage
          mkdir -p "$applet"
          cp -r plasmoid/. "$applet/"

          # D-Bus session activation (upstream's file names /usr/bin).
          install -Dm644 build/package/dbus/io.github.platforges.AIUsage1.service \
            $out/share/dbus-1/services/io.github.platforges.AIUsage1.service
          substituteInPlace $out/share/dbus-1/services/io.github.platforges.AIUsage1.service \
            --replace-fail /usr/bin/plasmoid-aiusage $out/bin/plasmoid-aiusage

          install -Dm644 build/package/config.example.yaml \
            $out/share/doc/plasmoid-aiusage/config.example.yaml
        '';
      };
    in
    {
      environment.systemPackages = [ aiUsage ];

      systemd.user.services.plasmoid-aiusage = {
        description = "plasmoid-aiusage Claude Code and Codex usage monitor";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        path = [ pkgs.coreutils ];
        serviceConfig = {
          Type = "dbus";
          BusName = "io.github.platforges.AIUsage1";
          ExecStartPre = ''+${pkgs.coreutils}/bin/mkdir -p -m 0700 %E/plasmoid-aiusage %S/plasmoid-aiusage'';
          ExecStart = "${aiUsage}/bin/plasmoid-aiusage serve";
          ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
          Restart = "on-failure";
          RestartSec = 10;
          Environment = [ "GOMAXPROCS=2" "GOMEMLIMIT=24MiB" ];
          NoNewPrivileges = true;
          PrivateDevices = true;
          ProtectHome = "read-only";
          ProtectSystem = "strict";
          ReadWritePaths = [ "%E/plasmoid-aiusage" "%S/plasmoid-aiusage" ];
        };
      };
    };
}

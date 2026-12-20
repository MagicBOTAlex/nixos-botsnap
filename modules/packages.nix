# Packages and user-facing services.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      repoPackages = with pkgs; [
        (filezilla.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./filezilla-concurrent-transfers.patch ];
        }))
        neovim wget iproute2 cheese pv curl fastfetch tree pigz ncdu screen
        nixfmt-tree ffmpeg kubectl kiwix unzip kdePackages.kdenlive
        firefox wl-clipboard killall pinta arduino-ide arduino-cli
        wireguard-tools bruno argocd go immich-cli gparted prismlauncher
        mission-center ungoogled-chromium inkscape signal-desktop unrar dig
        alsa-utils alsa-tools pulseaudioFull dnsmasq hunspell
        hunspellDicts.da-dk sublime-merge drawio haruna toybox gitoxide
        libGL yt-dlp jq opencode
        wezterm
        gh
        # Discord: the official client is x86_64-only; Vesktop (Electron + Vencord) runs natively on aarch64
        vesktop
      ];
      available = p: lib.meta.availableOn pkgs.stdenv.hostPlatform p;
    in
    {
      environment.systemPackages = lib.filter available repoPackages;

      fonts.packages = [
        (pkgs.runCommand "cozette-vector-nerd" {
          src = pkgs.fetchurl {
            url = "https://static.deprived.dev/CozetteVector-nerd.ttf";
            hash = "sha256-ARPAIDFCUOHnlMywNBA6jagEiKxprXK9MtW/z4z1pfU=";
          };
        } ''
          mkdir -p $out/share/fonts/truetype
          cp $src $out/share/fonts/truetype/CozetteVector-nerd.ttf
        '')
      ];

      virtualisation.docker.enable = true;
      services.printing.enable = true;

      programs.fish.enable = true;
      users.users.botsnap.shell = pkgs.fish;
      programs.starship.enable = true;

      programs.git = {
        enable = true;
        config = {
          user.name = "BOTAlex";
          user.email = "zhen@deprived.dev";
        };
      };
    };
}

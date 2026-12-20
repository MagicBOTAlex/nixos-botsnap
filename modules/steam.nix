# Steam: Valve's native aarch64 client (`steam_client_publicbeta_linuxarm64`).
#
# There is no aarch64 build of the Steam client in nixpkgs (`steam` is
# x86_64-only), so this module installs the host libraries the native client
# needs (sdl3/sdl3-image, gtk2, libvpx, ibus, libva, ffmpeg, X11,
# gdk-pixbuf/glib) plus a `steam` launcher. The client
# itself is fetched into ~/.local/share/Steam by the launcher on first run
# and updated by Steam afterwards. No FEX involved: the client is a real
# aarch64 binary. (x86_64 games still go through FEX/box64 via Proton.)
#
# The one piece that must exist before launch is the ~/.steam symlinks;
# the wrapper creates them if missing. LD_LIBRARY_PATH carries the host
# libraries steamui.so dlopens (libSDL3, gtk2, libvpx, ibus), since NixOS
# has no global library path. Also installs a .desktop entry: KRunner/Kickoff
# only index those, so without it Steam is invisible in the launcher search.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      libs = with pkgs; [
        sdl3
        sdl3-image
        gtk2
        libvpx
        ibus
        libva
        ffmpeg
        gdk-pixbuf
        glib
        libX11
        libXext
        libXfixes
        libXi
        libXrandr
        libXrender
        libXtst
        libglvnd
        libdrm
        libxcb
        libICE
        libSM
        libXinerama
        fontconfig
        freetype
        openal
        # steamwebhelper (CEF)
        libXcomposite
        libXdamage
        alsa-lib
        cairo
        cups
        dbus
        expat
        libgbm
        sdl2-compat
        nspr
        nss
        pango
        libxkbcommon
      ];
      steamWrapper = pkgs.writeShellScriptBin "steam" ''
        set -e
        STEAMROOT="$HOME/.local/share/Steam"
        ZIP="$HOME/Downloads/bins_linuxarm64_linuxarm64.zip"
        mkdir -p "$STEAMROOT/package" "$HOME/Downloads" "$HOME/.steam"
        if [ ! -x "$STEAMROOT/steamrtarm64/steam" ]; then
          FILE=$(curl -s client-update.steamstatic.com/steam_client_publicbeta_linuxarm64 \
            | grep -E '"file"[[:space:]]+"bins_linuxarm64_linuxarm64.zip' | cut -d '"' -f4 | head -n1)
          [ -n "$FILE" ] || { echo "steam: could not resolve the linuxarm64 manifest" >&2; exit 1; }
          if [ ! -f "$ZIP" ]; then
            curl -L -o "$ZIP" "client-update.steamstatic.com/$FILE"
          fi
          unzip -o -qq "$ZIP" -d "$STEAMROOT"
        fi
        [ -f "$STEAMROOT/package/beta" ] || echo publicbeta > "$STEAMROOT/package/beta"
        ln -sfn "$STEAMROOT" "$HOME/.steam/steam"
        ln -sfn "$STEAMROOT" "$HOME/.steam/root"
        ln -sfn "$STEAMROOT/linuxarm64" "$HOME/.steam/sdkarm64"
        ln -sfn "$STEAMROOT/steamrtarm64" "$STEAMROOT/steamrt64"
        touch "$STEAMROOT/.steam-enable-steamrt64-client"
        chmod -R u+rwx "$STEAMROOT/steamrtarm64" 2>/dev/null || true
        for b in steamwebhelper steamwebhelper.sh gldriverquery vulkandriverquery steamsysinfo steam; do
          chmod +x "$STEAMROOT/steamrtarm64/$b" 2>/dev/null || true
        done
        # NixOS has no /bin/bash; Steam's helper scripts assume it exists.
        for f in "$STEAMROOT"/steamrtarm64/*.sh "$STEAMROOT"/steam.sh; do
          [ -f "$f" ] && sed -i '1s|^#!/bin/bash|#!/usr/bin/env bash|' "$f" 2>/dev/null || true
        done
        # Steam's bundled libraries first: its SDL3 is newer than nixpkgs'.
        export LD_LIBRARY_PATH="$STEAMROOT/steamrtarm64:/run/current-system/sw/lib:${lib.makeLibraryPath libs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        exec "$STEAMROOT/steamrtarm64/steam" -noverifyfiles "$@"
      '';
      # No icon file is installed (no aarch64 steam package carries one), so
      # Icon=steam falls back to the generic application icon in launchers.
      steamDesktop = pkgs.writeTextFile {
        name = "steam.desktop";
        destination = "/share/applications/steam.desktop";
        text = ''
          [Desktop Entry]
          Name=Steam
          Comment=Access your Steam library and store
          GenericName=Digital distribution platform
          Exec=steam %U
          Icon=steam
          Terminal=false
          Type=Application
          Categories=Network;FileTransfer;Game;
          MimeType=x-scheme-handler/steam;x-scheme-handler/steam+vr;
          StartupWMClass=Steam
          StartupNotify=true
          Keywords=store;games;community;
          Actions=Store;Library;Community;Friends;Servers;BigPicture;

          [Desktop Action Store]
          Name=Store
          Exec=steam steam://store
          Icon=steam

          [Desktop Action Library]
          Name=Library
          Exec=steam steam://library
          Icon=steam

          [Desktop Action Community]
          Name=Community
          Exec=steam steam://community
          Icon=steam

          [Desktop Action Friends]
          Name=Friends
          Exec=steam steam://friends
          Icon=steam

          [Desktop Action Servers]
          Name=Servers
          Exec=steam steam://servers
          Icon=steam

          [Desktop Action BigPicture]
          Name=Big Picture
          Exec=steam steam://open/bigpicture
          Icon=steam
        '';
      };
    in
    {
      environment.systemPackages = [
        steamWrapper
        steamDesktop
        pkgs.curl
        pkgs.unzip
        pkgs.lsof
      ] ++ libs;

      hardware.graphics.enable = true;
    };
}

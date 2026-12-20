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
# The client runs inside a buildFHSEnv guest (adapted from
# thatwhichisdev/steam-asahi, without muvm - this kernel is natively 4K-page).
# Pressure-vessel game containers assume an FHS layout (/usr/bin/true,
# /etc/ld.so.cache, /usr/share/vulkan/icd.d); on bare NixOS those probes fail
# before a game starts ("bwrap: execvp true", missing ld.so.cache, no Vulkan
# ICDs). The FHS guest gives the client's whole process tree that layout.
# Games themselves should use ARM64 Proton (Windows builds); native x86_64
# Linux games through the FEX-Emu compat tool are not supported by this setup.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      libs = with pkgs; [
        sdl3
        sdl3-image
        gtk2
        # Tray icon: steamui dlopens libappindicator.so.1 at runtime; the
        # gtk3 indicator + deps must be on LD_LIBRARY_PATH (wrapper creates
        # a compat symlink named libappindicator.so.1 -> ...3.so.1).
        gtk3
        libdbusmenu-gtk3
        libappindicator-gtk3
        atk
        libepoxy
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
      # FHS guest for the client: standard /bin, /usr/bin and ld.so.cache for
      # Steam's pressure-vessel containers (see header). The ldconfig copy
      # avoids a symlink loop in nested containers (Nixpkgs' Steam does this).
      guestEnv = pkgs.buildFHSEnv {
        name = "steam-fhs-env";
        targetPkgs = p: libs ++ (with p; [
          bash
          coreutils
          curl
          file
          findutils
          gnugrep
          gnused
          gnutar
          gzip
          lsof
          pciutils
          procps
          unzip
          util-linux
          xdg-user-dirs
          xdg-utils
          xz
          networkmanager
          mesa
          vulkan-loader
        ]);
        includeClosures = true;
        runScript = pkgs.writeShellScript "steam-fhs-run" ''
          exec "$@"
        '';
        extraBuildCommands = "cp -f $out/usr/{bin,sbin}/ldconfig";
        profile = ''
          unset GIO_EXTRA_MODULES
          export XDG_DATA_DIRS="/run/opengl-driver/share:/usr/share:''${XDG_DATA_DIRS:-}"
          export LIBGL_DRIVERS_PATH=/run/opengl-driver/lib/dri
          export __EGL_VENDOR_LIBRARY_DIRS=/run/opengl-driver/share/glvnd/egl_vendor.d
          export SDL_JOYSTICK_DISABLE_UDEV=1
        '';
      };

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
        ln -sfn "$STEAMROOT/linux64" "$HOME/.steam/sdk64"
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
        # FEX-Emu's compat tool assumes FHS /usr/bin/printenv and dies with a
        # traceback before FEX starts; patch it to a PATH lookup (idempotent).
        FEXTOOL="$STEAMROOT/steamapps/common/FEX-Emu/fex-compat-tool"
        [ -f "$FEXTOOL" ] && sed -i "s|'/usr/bin/printenv'|'printenv'|" "$FEXTOOL" 2>/dev/null || true
        # pressure-vessel's capsule-capture-libs wants a readable ld.so.cache
        # in its var dir; seed an empty-but-valid one if missing.
        for pvroot in \
          "$STEAMROOT/steamapps/common/SteamLinuxRuntime_sniper/pressure-vessel-arm64" \
          "$STEAMROOT/steamapps/common/SteamLinuxRuntime_4-arm64/pressure-vessel"; do
          if [ -d "$pvroot" ] && [ ! -s "$pvroot/var/cache/ldconfig/ld.so.cache" ]; then
            mkdir -p "$pvroot/var/cache/ldconfig" 2>/dev/null || true
            ldconfig -C "$pvroot/var/cache/ldconfig/ld.so.cache" 2>/dev/null || true
          fi
        done
        # Steam Linux Runtime 4 (ARM64) launcher service tools, when installed
        # in the default library (needed for ARM64 Proton launches).
        runtime_tools="$STEAMROOT/steamapps/common/SteamLinuxRuntime_4-arm64/pressure-vessel/bin"
        if [ -x "$runtime_tools/steam-runtime-launcher-service" ]; then
          export PATH="$PATH:$runtime_tools"
        fi
        # Tray icon compat: Steam dlopens exactly "libappindicator.so.1";
        # nixpkgs ships it as libappindicator3.so.1. The guest ld.so.cache
        # is a stub, so /usr/lib64 is never searched - provide the symlink
        # on LD_LIBRARY_PATH instead (see exec line).
        mkdir -p "$STEAMROOT/compat-libs"
        ln -sf ${lib.getLib pkgs.libappindicator-gtk3}/lib/libappindicator3.so.1 \
          "$STEAMROOT/compat-libs/libappindicator.so.1"
        # Install a real Steam app icon (the client ships only a TGA logo);
        # the .desktop entry's Icon=steam otherwise resolves to a generic
        # glyph in launchers/taskbars.
        ICON="$HOME/.local/share/icons/hicolor/256x256/apps/steam.png"
        if [ ! -f "$ICON" ] && [ -f "$STEAMROOT/resource/steam_logo_big.tga" ]; then
          mkdir -p "$(dirname "$ICON")"
          ffmpeg -y -loglevel error -i "$STEAMROOT/resource/steam_logo_big.tga" "$ICON" 2>/dev/null || true
        fi
        # Steam's bundled libraries first: its SDL3 is newer than nixpkgs'.
        # Set inside the FHS guest so the guest's own libraries cannot shadow
        # the bundled ones (same ordering as Valve's bootstrap).
        exec ${guestEnv}/bin/steam-fhs-env ${pkgs.coreutils}/bin/env \
          "LD_LIBRARY_PATH=$STEAMROOT/compat-libs:$STEAMROOT/steamrtarm64:${lib.makeLibraryPath libs}:/run/current-system/sw/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
          "$STEAMROOT/steamrtarm64/steam" -noverifyfiles "$@"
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

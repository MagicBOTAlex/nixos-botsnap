# Spotify (x86_64-only) under box64 instead of the system-wide FEX.
#
# Under FEX, Spotify crashes after a minute or two (a SEGV inside FEX itself; x86
# Chromium and other apps run fine, and Spotify runs fine under qemu-user, so it is
# a FEX bug). box64 runs it stably and cheaply: it translates only Spotify's own
# code and forwards calls into GTK, GL, X11, NSS, libc and so on to the native
# aarch64 libraries.
#
# FEX stays the global x86_64 binfmt handler (modules/fex.nix). The launcher
# enters a user + mount namespace, mounts a private binfmt_misc there (Linux >= 6.7)
# and registers box64 as the x86_64 handler inside it, so Spotify and every helper
# process it spawns (renderer, GPU, utility, crashpad) run under box64 while the
# rest of the system keeps using FEX.
#
# box64 looks for the native libraries it wraps on LD_LIBRARY_PATH. NixOS has no
# global library path, so they are listed here; any library box64 cannot find
# natively falls back to the x86 copy, and some of those (libudev, libssp) need libc
# symbols box64 does not provide, which makes Spotify fail to start. The dynamic
# loader skips libraries of the wrong architecture, so the x86 directories the
# Spotify wrapper prepends and these aarch64 ones coexist on one path.
#
# Building (and theming) the x86_64 Spotify needs an x86_64 builder: `nrb` uses the
# desktop when it is reachable; otherwise the path must already be in the store.
{ inputs, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      x86 = import inputs.nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      # Themed with spicetify (github:Gerg-L/spicetify-nix, GPL-3.0): the same theme and
      # extensions as the desktop. Built from the x86_64 package set; the result is
      # still the x86 Spotify, now with a patched xpui, and runs under box64 below.
      spicePkgs = inputs.spicetify-nix.legacyPackages.x86_64-linux;
      spotify = inputs.spicetify-nix.lib.mkSpicetify x86 {
        enabledExtensions = with spicePkgs.extensions; [ adblock fullAppDisplay ];
        theme = spicePkgs.themes.comfy;
        wayland = false; # Xwayland, as the launcher already passes --ozone-platform=x11
      };

      nativeLibs = with pkgs; [
        nss nspr cups.lib mesa libgbm systemd alsa-lib libdrm avahi gnutls p11-kit
        libidn2 libtasn1 nettle gmp gtk3 glib.out pango.out cairo atk at-spi2-atk
        at-spi2-core libxkbcommon dbus.lib expat libgcc.lib zlib freetype
        fontconfig.lib harfbuzz libpulseaudio libxcb libx11 libxext libxrandr
        libxcomposite libxdamage libxfixes libxshmfence libxi libxrender libxtst
        libxscrnsaver libxcursor curl.out openssl.out libnotify libsecret libGL
        libglvnd vulkan-loader wayland libayatana-appindicator libayatana-indicator
        ayatana-ido libdbusmenu-gtk3 libsm libice libuuid.lib gdk-pixbuf
        ffmpeg-headless.lib pciutils libva
      ];

      # x86_64 ELF executables (same magic/mask as modules/fex.nix)
      magic = ''\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x3e\x00'';
      mask = ''\xff\xff\xff\xff\xff\xfe\xfe\x00\x00\x00\x00\x00\x00\x00\x00\x00\xfe\xff\xff\xff'';

      launcher = pkgs.writeShellApplication {
        name = "spotify";
        runtimeInputs = [ pkgs.util-linux ];
        text = ''
          if [ "''${SPOTIFY_BOX64_INNER:-}" != 1 ]; then
            exec unshare --user --map-root-user --mount env SPOTIFY_BOX64_INNER=1 "$0" "$@"
          fi
          mount -t binfmt_misc binfmt_misc /proc/sys/fs/binfmt_misc
          printf '%s\n' ':x86_64:M::${magic}:${mask}:${pkgs.box64}/bin/box64:F' \
            > /proc/sys/fs/binfmt_misc/register
          export LD_LIBRARY_PATH=${lib.makeLibraryPath nativeLibs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
          export BOX64_LOG=''${BOX64_LOG:-0}
          exec ${spotify}/bin/spotify --no-zygote --ozone-platform=x11 "$@"
        '';
      };

      desktopItem = pkgs.makeDesktopItem {
        name = "spotify";
        desktopName = "Spotify";
        genericName = "Music Player";
        exec = "spotify %U";
        icon = pkgs.fetchurl {
          url = "https://static.deprived.dev/nixos/images/jukebox.png";
          hash = "sha256-V/9vAV3Ln1gyDGmkBkRGieOfdsnLyMk1OrYJh27dMSc=";
        };
        categories = [ "Audio" "Music" "Player" "AudioVideo" ];
        mimeTypes = [ "x-scheme-handler/spotify" ];
        startupWMClass = "spotify";
      };
    in
    {
      environment.systemPackages = [ launcher desktopItem ];
    };
}

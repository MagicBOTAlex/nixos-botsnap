# https://nix-community.github.io/plasma-manager/options.xhtml

{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  toggles = import ./../toggles.nix;
  # Wallpapers are not fetched at build time: the original URLs are gone.
  # Drop a file in ~/Pictures and set it in System Settings, or point this at
  # a local path.
in
{
  imports = [ ./ydotoolShortcuts.nix ];

  programs.plasma = {
    enable = true;
    # Start-menu (Kickoff) button shows the NixOS snowflake, like the desktop
    # (there it was set by hand). Only that one key is touched: declaring the
    # panels here would rebuild the panel layout and drop manual changes.
    startup.desktopScript."kickoff-nixos-icon".text = ''
      panels().forEach(function (p) {
        p.widgets("org.kde.plasma.kickoff").forEach(function (w) {
          w.currentConfigGroup = ["General"];
          w.writeConfig("icon", "nix-snowflake-white");
        });
      });
    '';
    # Merge into the existing KDE config instead of replacing it: replacing
    # wipes every shortcut and component that is not declared here.
    overrideConfig = false;
    workspace = {
      colorScheme = "BreezeDark";
      theme = "breeze_cursors";
      #
    };

    powerdevil.AC = {
      autoSuspend.action = "nothing";
      powerButtonAction = "shutDown";
    };

    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    # Shortcuts =====================================
    hotkeys.commands = {

      "launch-missioncenter" = {
        name = "Launches the windows task manager alternative";
        key = "Ctrl+Shift+Esc";
        command = "missioncenter";
      };

      "screenshot-to-clipboard" = {
        name = "Region screenshot to clipboard";
        key = "Meta+Shift+S";
        command = "spectacle -brc";
      };

      "qalculate" = {
        name = "Windows like quick calculate";
        key = "Alt+Space";
        command = "qalculate-qt";
      };
    };

    spectacle.shortcuts.launch = "";

    window-rules = [
      {
        description = "Keep Qalculate on top";
        match = {
          window-class = {
            value = ".*Qalculate.*";
            type = "regex";
            match-whole = false;
          };
        };
        apply = {
          above = {
            value = true;
            apply = "force";
          };
        };
      }
    ];

    shortcuts = {
      plasmashell."activate application launcher" = "Meta+S";
      plasmashell."kill window" = "Shift+Alt+F4";
      kwin = {
        "Window Maximize" = "Meta+Up";
        # Meta+F1 is the terminal hotkey (homeModules/wezterm.nix); keep the
        # desktop switch on KDE's other default binding only.
        "Switch to Desktop 1" = "Ctrl+F1";
      };
      "services/systemsettings.desktop"."_launch" = [ ];
      # Alt+Space is the qalculate hotkey (hotkeys.commands.qalculate below,
      # like on the desktop), but KRunner's built-in defaults include Alt+Space
      # and it grabs the key first. Replace its binding with Alt+F2 only:
      # a plain key list, not the desktop's "Search<TAB>Alt+F2" entry, which
      # this KGlobalAccel version rejects and falls back to defaults for.
      "services/org.kde.krunner.desktop"."_launch" = [ "Alt+F2" ];
    };

    configFile = {
      # Naw, screw the volume change sound notification
      "plasmaparc"."General"."AudioFeedback" = false;
      # Screw this advertizement for firefox extension
      "kded5rc"."Module-browserintegrationreminder"."autoload" = false;
      # Fuck the hot corner thingy that makes overview
      "kwinrc"."Effect-overview"."BorderActivate" = 9;
      "kdeglobals"."General"."fixed" = "CozetteVector-nerd,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1,nerd";
      "kdeglobals"."Shortcuts"."OpenContextMenu" = "Shift+F10";
      "klaunchrc"."BusyCursorSettings"."Bouncing" = false;
      "klaunchrc"."FeedbackStyle"."BusyCursor" = false;
      "klaunchrc"."FeedbackStyle"."TaskbarButton" = false;
      "kscreenlockerrc"."Daemon"."RequirePassword" = true;
      "kcminputrc"."Keyboard"."RepeatRate" = 128;
      "kcminputrc"."Keyboard"."RepeatDelay" = 300;
      kxkbrc.Layout.Use = true;
      kxkbrc.Layout.VariantList = "nodeadkeys";
      "klipperrc"."General"."IgnoreImages" = false;
      "klipperrc"."General"."MaxClipItems" = 200;
      "kxkbrc"."Layout"."DisplayNames" = ",";
      "kxkbrc"."Layout"."LayoutList" = "dk,cn";
      "kwinrc"."Wayland"."InputMethod" =
        "/run/current-system/sw/share/applications/fcitx5-wayland-launcher.desktop";

    };
  };

  home.packages = with pkgs; [
    qalculate-qt
    inputs.plasma-manager.packages.${pkgs.stdenv.hostPlatform.system}.rc2nix
    xdg-desktop-portal
    kdePackages.xdg-desktop-portal-kde
  ];

  # fcitx5 owns the keyboard layout on KDE Wayland: at every start it writes its
  # group's layout into kxkbrc, and its default group is plain "us". KWin keeps the
  # layout it loaded at login, so this only showed after a hibernate resume made KWin
  # re-read kxkbrc (2026-12-06: US layout after resume). Danish (no dead keys) first,
  # Pinyin second (Ctrl+Space switches). force: fcitx5 rewrites this file on exit,
  # and home-manager puts it back on every activation.
  xdg.configFile."fcitx5/profile" = {
    force = true;
    text = ''
      [Groups/0]
      Name=Default
      Default Layout=dk-nodeadkeys
      DefaultIM=keyboard-dk-nodeadkeys

      [Groups/0/Items/0]
      Name=keyboard-dk-nodeadkeys
      Layout=

      [Groups/0/Items/1]
      Name=pinyin
      Layout=

      [GroupOrder]
      0=Default
    '';
  };

  home.file.".config/kwalletrc".text = ''
    [Wallet]
    Close When Idle=false
    Close on Screensaver=false
    Enabled=false
    First Use=false
    Idle Timeout=10
    Launch Manager=false
    Leave Manager Open=false
    Leave Open=true
    Prompt on Open=false
    Use One Wallet=true

    [org.freedesktop.secrets]
    apiEnabled=true
  '';

  programs = {
    konsole = {
      enable = true;
      defaultProfile = "main";

      profiles."main" = {
        font = {
          name = "CozetteVector-nerd";
          size = 14;
        };

        # extraConfig = { Keyboard = { "Control+V" = "paste"; }; };
      };
    };
  };
}

{ pkgs, lib, ... }:
let
  toggles = import ./../toggles.nix;
  mineIcon = ../files/wezterm-mineicon.png;
in
{
  programs.wezterm = {
    enable = true;
    package = pkgs.wezterm;

    extraConfig = ''
      local wezterm = require "wezterm"
      local config = wezterm.config_builder()
      local act = wezterm.action

      config.font = wezterm.font("CozetteVector-nerd")
      config.font_size = 14.0

      config.keys = {
        { key = 'v', mods = 'CTRL', action = act.PasteFrom('Clipboard') },
        { key = 'Backspace', mods = 'CTRL', action = act.SendKey({ key = 'w', mods = 'CTRL' }) },
        { key = 'v', mods = 'CTRL|SHIFT', action = act.SendKey { key = 'v', mods = 'CTRL' } },
      }

      config.enable_wayland = false
      config.color_scheme = 'Catppuccin Mocha'
      config.window_icon = "${mineIcon}"

      return config
    '';

    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.plasma = {
    hotkeys.commands."wezterm" = {
      name = "Launch Wezterm";
      key = "Meta+F1";
      command = "wezterm";
    };
  };

  xdg.desktopEntries."org.wezfurlong.wezterm" = {
    name = "WezTerm";
    comment = "A GPU-accelerated cross-platform terminal emulator and multiplexer";
    icon = mineIcon;
    exec = "wezterm start --cwd .";
    categories = [
      "System"
      "TerminalEmulator"
    ];
    terminal = false;
    settings = {
      StartupWMClass = "org.wezfurlong.wezterm";
    };
  };
}

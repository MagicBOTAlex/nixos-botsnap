# ydotool: the keyboard-mouse hotkeys in home/configs/ydotoolShortcuts.nix
# call `ydotool`, so the daemon, the binary and the uinput access must exist.
{ config, ... }:
{
  config.nixos.modules.botsnap = {
    programs.ydotool.enable = true;

    users.users.botsnap.extraGroups = [
      "uinput"
      "ydotool"
    ];

    environment.variables.YDOTOOL_SOCKET = "/run/ydotoold/socket";
  };
}

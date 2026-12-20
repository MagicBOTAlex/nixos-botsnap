# The old evremap rule, retargeted at this machine's internal keyboard
# (the config in the repo named an ITE keyboard from another machine).
{ config, ... }:
{
  config.nixos.modules.botsnap = {
    services.evremap = {
      enable = true;
      settings = {
        device_name = "hid-over-i2c 1025:174B Keyboard";
        remap = [
          {
            input = [ "KEY_LEFTALT" "KEY_LEFTCTRL" ];
            output = [ "KEY_RIGHTALT" ];
          }
          {
            input = [ "KEY_LEFTMETA" "KEY_LEFTCTRL" ];
            output = [ "KEY_LEFTALT" "KEY_LEFTCTRL" ];
          }
        ];
      };
    };
  };
}

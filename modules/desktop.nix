# Desktop: Plasma 6 on SDDM, autologin as botsnap.
{ config, lib, ... }:
{
  config.nixos.modules.botsnap = {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };
    services.displayManager.autoLogin = {
      enable = true;
      user = "botsnap";
    };
    services.xserver.xkb.layout = "dk";
  };
}

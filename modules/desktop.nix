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
    # Auto-unlock KWallet at login (wallet password == login password) so the
    # Secret Service is available from session start (Steam CEF needs it;
    # without it the Store page stays black with keyring errors).
    security.pam.services.sddm-autologin.kwallet.enable = true;
    services.xserver.xkb.layout = "dk";
  };
}

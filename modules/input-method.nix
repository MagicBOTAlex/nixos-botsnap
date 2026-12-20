# fcitx5 (the old chineseInput.nix).
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, ... }:
    {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5 = {
          waylandFrontend = true;
          addons = with pkgs; [
            fcitx5-gtk
            kdePackages.fcitx5-qt
            kdePackages.fcitx5-chinese-addons
            fcitx5-nord
          ];
        };
      };
    };
}

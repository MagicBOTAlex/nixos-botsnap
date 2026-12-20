# Mineboot: Minecraft-themed boot/login, adapted from MagicBOTAlex/nixos-laptop
# (modules/bootOptions.nix + submodules/plasma6.nix there). Plymouth "mc"
# splash + quiet boot params + minesddm greeter theme. The GRUB world-select
# theme does not apply here (systemd-boot UKI on Snapdragon). Kernel params
# APPEND to the platform cmdline (resume/hibernate params untouched).
{ inputs, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    {
      boot = {
        # Keep the Plymouth splash from being interrupted by kernel/udev messages.
        consoleLogLevel = 0;
        initrd.verbose = false;
        kernelParams = [
          "quiet"
          "udev.log_level=0"
          "rd.udev.log_level=0"
          "systemd.show_status=false"
          "rd.systemd.show_status=false"
          "vt.global_cursor_default=0"
        ];
        plymouth = {
          enable = true;
          theme = "mc";
          themePackages = [
            inputs.minemouth.packages.${pkgs.stdenv.hostPlatform.system}.plymouth-minecraft-theme
          ];
        };
      };

      services.displayManager.sddm.theme = "minesddm";

      # The minesddm QML only imports QtQuick/Controls/Window/Models, so
      # qtgraphicaleffects and layer-shell-qt from the x86 config are not
      # needed (libsForQt5.layer-shell-qt no longer exists in this nixpkgs).
      environment.systemPackages = with pkgs; [
        inputs.minesddm.packages.${pkgs.stdenv.hostPlatform.system}.default
        qt5.qtbase
        qt5.qtquickcontrols2
      ];
    };
}

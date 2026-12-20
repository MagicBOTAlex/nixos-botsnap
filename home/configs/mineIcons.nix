# Minecraft-style app icons, the same set as the desktop's mineIcons module
# (hosted at https://static.deprived.dev/nixos/images/).
#
# The desktop swaps icons with overrideAttrs, which rebuilds each package; on this
# aarch64 laptop that would mean compiling e.g. Dolphin. Instead, each app's
# .desktop file is copied into ~/.local/share/applications with its Icon= line
# replaced. That copy takes precedence over the system one (XDG data dirs), so
# launchers, the task manager and KRunner show the new icon, and no package is
# rebuilt.
{ pkgs, lib, ... }:
let
  icon = name: hash: pkgs.fetchurl {
    url = "https://static.deprived.dev/nixos/images/${name}";
    inherit hash;
  };
  icons = {
    beacon = icon "beacon.png" "sha256-K06YsB5qV+sJJnh51umBXgP4wHQ+aZGvuXs5+Imb5/Y=";
    chest = icon "chest.png" "sha256-v3hP7D6b9b3qVOef4VlC4kHytaefdXYlFxAj2iaFxuo=";
  };

  # desktop file name -> { package; icon }
  apps = {
    "firefox.desktop" = { package = pkgs.firefox; icon = icons.beacon; };
    "org.kde.dolphin.desktop" = { package = pkgs.kdePackages.dolphin; icon = icons.chest; };
  };

  withIcon = file: a: pkgs.runCommand "mine-icon-${file}" { } ''
    sed "s|^Icon=.*|Icon=${a.icon}|" ${a.package}/share/applications/${file} > $out
  '';
in
{
  xdg.dataFile = lib.mapAttrs' (file: a: lib.nameValuePair "applications/${file}" {
    source = withIcon file a;
  }) apps;
}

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
    diamondOre = icon "diamond_ore.png" "sha256-0DNaraiDEv25AVHUWYtt1JRDxyd0UTwKn5JFvDEyKwk=";
  };

  # desktop file name -> { package; icon; name (optional: new display name) }
  apps = {
    "firefox.desktop" = { package = pkgs.firefox; icon = icons.beacon; };
    "org.kde.dolphin.desktop" = { package = pkgs.kdePackages.dolphin; icon = icons.chest; };
    # Vesktop, shown as Discord
    "vesktop.desktop" = { package = pkgs.vesktop; icon = icons.diamondOre; name = "Discord"; };
    # WezTerm (the reference desktop used the Iso Computer icon)
    "org.wezfurlong.wezterm.desktop" = { package = pkgs.wezterm; icon = ../files/wezterm-mineicon.png; };
  };

  withIcon = file: a: pkgs.runCommand "mine-icon-${file}" { } ''
    sed -e "s|^Icon=.*|Icon=${a.icon}|" ${lib.optionalString (a ? name) ''
      -e "s|^Name=.*|Name=${a.name}|" -e "/^Name\[/d" ''} ${a.package}/share/applications/${file} > $out
  '';
in
{
  xdg.dataFile = lib.mapAttrs' (file: a: lib.nameValuePair "applications/${file}" {
    source = withIcon file a;
  }) apps;
}

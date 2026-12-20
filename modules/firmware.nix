# Optional proprietary firmware (Wi-Fi board file, DSP blobs). Not in any repo.
# Set only when the local copy exists, so evaluation works without it.
{ config, ... }:
let
  # First copy that exists: on the laptop, or on the desktop that builds for
  # it (same content, so the same store path either way).
  candidates = [
    /home/botsnap/projects/snapdragon/firmware-backup
    /home/botmain/Desktop/projects/2026/purwa-nix/firmware-backup
  ];
  found = builtins.filter builtins.pathExists candidates;
  dir = if found == [ ] then null else builtins.head found;
in
{
  config.nixos.modules.botsnap = {
    snapdragon.firmware.path = dir;
  };
}

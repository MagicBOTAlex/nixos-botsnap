# Optional proprietary firmware (Wi-Fi board file, DSP blobs). Not in any repo.
# Set only when the local copy exists, so evaluation works without it.
{ config, ... }:
let
  dir = /home/botsnap/projects/snapdragon/firmware-backup;
in
{
  config.nixos.modules.botsnap = {
    snapdragon.firmware.path = if builtins.pathExists dir then dir else null;
  };
}

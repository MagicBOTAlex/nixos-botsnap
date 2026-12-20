# Optional proprietary firmware (Wi-Fi board file, DSP blobs). Not in any repo.
{ config, ... }:
{
  config.nixos.modules.botsnap = {
    snapdragon.firmware.path = /home/botsnap/projects/snapdragon/firmware-backup;
  };
}

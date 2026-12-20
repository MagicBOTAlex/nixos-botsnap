# Optional proprietary firmware (Wi-Fi board file, DSP blobs). Not in any repo.
# Set only when the local copy exists, so evaluation works without it.
{ config, ... }:
let
  # First copy that exists: on the laptop, or on the desktop that builds for
  # it (same content, so the same store path either way). Use if/else so the
  # other user's (often unreadable) home is not even stat'ed.
  dir =
    if builtins.pathExists /home/botsnap/Downloads/acer/firmware-backup then
      /home/botsnap/Downloads/acer/firmware-backup
    else if builtins.pathExists /home/botmain/Downloads/acer/firmware-backup then
      /home/botmain/Downloads/acer/firmware-backup
    else
      null;
in
{
  config.nixos.modules.botsnap = {
    snapdragon.firmware.path = dir;
    # DSP speaker protection with V/I feedback in the normal system (not only the
    # spk-protect boot entry). Its topology is calibrated for this unit and lives in the
    # same firmware tree (speaker-protection/); without it nothing changes.
    aspire.speakerVi.asDefault = true;
  };
}

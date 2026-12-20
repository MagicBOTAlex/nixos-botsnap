# Optional proprietary firmware (Wi-Fi board file, DSP blobs). Not in any repo.
# Set only when the local copy exists, so evaluation works without it.
{ config, ... }:
let
  # First copy that exists: on the laptop, or on the desktop that builds for
  # it (same content, so the same store path either way).
  candidates = [
    /home/botsnap/Downloads/acer/firmware-backup
    /home/botmain/Downloads/acer/firmware-backup
  ];
  found = builtins.filter builtins.pathExists candidates;
  dir = if found == [ ] then null else builtins.head found;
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

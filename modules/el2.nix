# EL2/KVM boot (snapdragon-nix nixos/el2.nix). botsnap boots at EL2 by
# default: every generation's main entry is EL2, and an "el1" entry (Gunyah,
# with the NPU) is the fallback. Hibernation therefore always resumes through
# the generation that wrote the image. The NPU is off at EL2 (CDSP disabled in
# the EL2 DTB), so the keepawake service is off; see
# snapdragon-nix docs/el2.md.
# tcblaunch.exe comes from the firmware tree (firmware.nix), like the DSP blobs;
# without it nothing EL2-related is installed.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { config, lib, ... }:
    {
      aspire.el2.enable = lib.mkDefault (config.aspire.el2.tcblaunch != null);
      aspire.el2.default = lib.mkDefault config.aspire.el2.enable;
      # The CDSP is disabled in the EL2 DTB (attach-only dies in
      # sleep_statsi.c:537 and PAS cannot re-establish the firmware-only
      # QDSP6SS clock), so the keepawake service has no device to vote on.
      # NPU at EL2 is deferred; keep this off.  To revisit, re-enable the
      # CDSP node and this service together.
      aspire.el2.npuKeepAwake.enable = false;
      aspire.el2.npuKeepAwake.busyMs = 16;
    };
}

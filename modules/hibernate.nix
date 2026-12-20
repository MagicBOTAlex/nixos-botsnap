# Hibernation (S4). Platform side (kernel patches, initrd Wi-Fi bring-up,
# pre/post hooks): snapdragon.hibernate, see snapdragon/docs/hibernate.md.
#
# The swapfile is NOT created by Nix: /swap/hibernate.swap (32 GiB) was made
# by hand (dd + mkswap). Never recreate or move it, or resume_offset below is
# wrong. Re-measure after any change:
#   sudo filefrag -v /swap/hibernate.swap   # physical_offset of extent 0
# Resume location: the root partition (nvme0n1p6) + that offset (4 KiB units).
#
# After resume, audio, battery readings and the NPU are off until the next
# reboot (the DSPs can't be restarted after a restore yet). Wi-Fi and
# Bluetooth come back.
{ ... }:
{
  config.nixos.modules.botsnap = {
    snapdragon.hibernate.enable = true;
    swapDevices = [ { device = "/swap/hibernate.swap"; } ];
    boot.resumeDevice = "/dev/disk/by-partuuid/e437d30d-3904-473f-a35e-ffa60e85adcd";
    boot.kernelParams = [ "resume_offset=148625408" ];
  };
}

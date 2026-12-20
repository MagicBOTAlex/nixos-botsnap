# FEX-Emu: run x86_64 Linux binaries on this aarch64 machine.
# Registers the kernel binfmt handler so any x86-64 ELF is executed through FEX
# (this also makes chroots / FEXBash work). Needs a rootfs, see
# ~/.local/share/fex-emu/RootFS (FEXRootFSFetcher).
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.fex ];

      boot.binfmt.registrations.x86_64 = {
        interpreter = "${pkgs.fex}/bin/FEX";
        magicOrExtension = ''\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x3e\x00'';
        mask = ''\xff\xff\xff\xff\xff\xfe\xfe\x00\x00\x00\x00\x00\x00\x00\x00\x00\xfe\xff\xff\xff'';
        preserveArgvZero = true;
        fixBinary = true;
      };
    };
}

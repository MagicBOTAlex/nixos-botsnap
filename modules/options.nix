# One lower-level module name: everything this host adds to the platform.
{ lib, ... }:
{
  options.nixos.modules.botsnap = lib.mkOption {
    type = lib.types.deferredModule;
    default = { };
  };
}

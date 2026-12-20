# nixpkgs-unstable alongside the pinned nixpkgs: pkgs.unstable.<name> in this config,
# and `nix shell nixpkgs-unstable#<name>` / `nix run nixpkgs-unstable#<name>` on botsnap.
{ inputs, ... }:
{
  config.nixos.modules.botsnap = {
    nixpkgs.overlays = [
      (final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        };
      })
    ];
    nix.registry.nixpkgs-unstable.flake = inputs.nixpkgs-unstable;
  };
}

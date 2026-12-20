# botsnap

Personal NixOS configuration for **botsnap**, an Acer Aspire 14 AI
(Snapdragon X1P42100). The hardware platform — kernel, device tree, firmware,
drivers — comes from the [`snapdragon`](../snapdragon) flake.

The flake follows the [dendritic pattern](https://github.com/mightyiam/dendritic):
every file under `modules/` is a flake-parts module, `flake.nix` only wires
inputs and the import tree.

## Layout

```
modules/
  host.nix       the NixOS configuration (imports the platform + this repo)
  options.nix    the nixos.modules.botsnap option
  user.nix       the botsnap account and SSH keys
  system.nix     hostname, locale, nix settings
  desktop.nix    Plasma 6, SDDM, autologin
  packages.nix   packages and services
  firmware.nix   path to the local vendor firmware
home/
  home.nix       home-manager entry point
  configs/       plasma-manager configuration (desktop, shortcuts, wallpaper)
  modules/       editor and shell configuration
```

## Build and switch

The platform flake is private for now, so builds override its input:

```sh
nixos-rebuild switch --flake .#botsnap \
  --override-input snapdragon path:/home/botsnap/projects/snapdragon
```

Evaluation is impure because the vendor firmware is referenced by a local
absolute path.

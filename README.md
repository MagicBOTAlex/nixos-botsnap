# nixos-botsnap

Personal NixOS configuration for **botsnap**, an Acer Aspire 14 AI
(Snapdragon X1P42100). The hardware platform — kernel, device tree, firmware,
drivers — comes from the [`snapdragon-nix`](https://github.com/MagicBOTAlex/snapdragon-nix)
flake.

The machine: [Acer Aspire 14 AI (A14-11M), Snapdragon X1, 32 GB / 1 TB, 14" IPS](https://www.elgiganten.dk/product/computer-kontor/computere/barbar-computer/acer-aspire-14-ai-snap-x1321024ips-14-copilot-pc/945761#specifications)
— full specs in the `snapdragon-nix` README.

Dendritic pattern: `flake.nix` only wires inputs and imports `modules/`.
Every file in `modules/` is a flake-parts module that adds to one
`nixos.modules.botsnap` deferred module.

## Walkthrough

A 30 s timelapse of one unattended run, filmed on 2026-12-06:

https://github.com/user-attachments/assets/ef2e8ed3-c2f9-4dd4-afb5-482e60eddaa9

Not playing (for example in Firefox)? Open the video directly: [walkthrough.mp4](https://github.com/user-attachments/assets/ef2e8ed3-c2f9-4dd4-afb5-482e60eddaa9) (copy in the repo: [`docs/media/walkthrough.mp4`](docs/media/walkthrough.mp4)).

1. Cold boot to the desktop.
2. Terminal with fastfetch.
3. Keyboard backlight toggled.
4. `systemctl suspend-then-hibernate`: s2idle, an RTC wake on the CPU timer (`rtc-cntp` from snapdragon-nix), the hibernate image, then a real power-off.
5. The ADSP RTC alarm powers the laptop back on, and it resumes into the same session, with the terminal still showing the same fastfetch output.

## Layout

```
modules/
  options.nix        the nixos.modules.botsnap option
  host.nix           nixosConfigurations.botsnap (platform + this repo)
  user.nix           the botsnap account and SSH keys
  system.nix         hostname, locale, nix settings
  desktop.nix        Plasma 6, SDDM, autologin
  packages.nix       packages and services
  dev.nix            python, node, nvim tooling, platformio, mosh, nix-ld
  input-method.nix   fcitx5
  evremap.nix        keyboard remaps
  ydotool.nix        ydotool daemon for the keyboard-mouse hotkeys
  firmware.nix       path to the local vendor firmware (laptop or build desktop)
  hibernate.nix      hibernation: swapfile, resume location, platform hooks
  el2.nix            boot at EL2 (KVM) by default, "el1" entry as the fallback
  fex.nix            FEX-Emu binfmt for x86_64 binaries
  spotify.nix        x86_64 Spotify under box64, spicetify theme, jukebox icon
  self-build.nix     `nrb`: rebuild on the laptop, the desktop as builder if reachable
  unstable.nix       pkgs.unstable and the nixpkgs-unstable registry entry
  wg-countr.nix      WireGuard to botserver (198.222.0.8) with a watchdog
home/
  home.nix           home-manager entry point
  modules/fish.nix   aliases and abbreviations
  modules/nvim.nix   editor configuration
  homeModules/       wezterm and btop configuration
  configs/           plasma-manager configuration
docs/
  keybinds.md        every custom shortcut
  fex.md             FEX/rootfs state
```

## Build and switch

The platform flake is private, so local builds override its input:

```sh
cd ~/projects/nixos-botsnap
nix build --impure --override-input snapdragon path:$HOME/projects/snapdragon-nix \
  -o result .#nixosConfigurations.botsnap.config.system.build.toplevel

sudo nix-env -p /nix/var/nix/profiles/system --set "$(readlink -f result)"
sudo "$(readlink -f result)"/bin/switch-to-configuration switch
```

Evaluation is impure because the optional vendor firmware is referenced by an
absolute local path (`modules/firmware.nix`).

### Building on the desktop (preferred)

Building on the laptop takes half an hour or more for a kernel change. On an
x86_64 machine the same command cross-compiles the kernel (see the platform's
`build-pkgs.nix`); then copy the system over and activate it there:

```sh
cd ~/Desktop/projects/2026/nixos-botsnap
nix build --impure --override-input snapdragon path:$HOME/Desktop/projects/2026/snapdragon-nix \
  --print-out-paths --no-link .#nixosConfigurations.botsnap.config.system.build.toplevel
nix copy --no-check-sigs --to ssh-ng://botsnap@192.168.50.218 /nix/store/…-nixos-system-botsnap-…

# on the laptop
sudo nix-env -p /nix/var/nix/profiles/system --set /nix/store/…-nixos-system-botsnap-…
sudo /nix/store/…-nixos-system-botsnap-…/bin/switch-to-configuration boot   # or switch
```

`modules/firmware.nix` finds the vendor firmware in `~/Downloads/acer/firmware-backup`
on either machine (never in a repo); the copies
are identical, so the store path is the same.

## Notes

- `home/configs/sharedPlasma.nix` uses `overrideConfig = false`, so
  plasma-manager merges into the existing KDE configuration instead of
  replacing it. Shortcuts and other settings changed in System Settings
  persist across rebuilds.
- The wezterm hotkey (`Meta+F1`) and the ydotool keyboard-mouse hotkeys need
  `home/homeModules/wezterm.nix` and `modules/ydotool.nix`; both are included.
- FEX-Emu is registered for x86-64 binaries; see `docs/fex.md` for the rootfs.
- Spotify (x86_64-only) runs under box64, not FEX: FEX crashes it after a minute or
  two. `modules/spotify.nix` registers box64 as the x86_64 handler in a private
  binfmt_misc mount for Spotify and its helpers only, so FEX stays the global
  handler. Theme: spicetify comfy with adblock and fullAppDisplay.
- Hibernate (`systemctl hibernate`) works: after a restore the display, audio
  and mic, NPU, battery readings, Wi-Fi, Bluetooth, camera and video decode all
  come back, and the restored session can sleep (s2idle) and wake on the power
  button. `/swap/hibernate.swap` must never be recreated or moved, or the
  `resume_offset` in `modules/hibernate.nix` is wrong. Platform details:
  `snapdragon-nix/docs/hibernate.md`.
- Boots at EL2 with KVM (`modules/el2.nix`, snapdragon-nix `aspire.el2.default`):
  every generation's main entry is EL2, and its "el1" entry (under Gunyah) is the
  fallback and the one with the NPU. Hibernate and suspend-then-hibernate work at
  both levels; boot the newest main entry after a hibernate (the other entry
  refuses the image and starts fresh). Don't pin an entry with
  `bootctl set-default`. Details: `snapdragon-nix/docs/el2.md`.
- `systemctl poweroff` stays off, and `systemctl suspend-then-hibernate` works:
  s2idle, a timed wake after `HibernateDelaySec`, then hibernate. Both came
  from the platform (2026-12-06, see the walkthrough above).
- Battery charge limit: `charge_control_end_threshold` on `qcom-battmgr-bat`
  works; at 80 % charging stops and holds. It is 100 % by default.

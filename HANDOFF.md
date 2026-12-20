# Handoff — 2026-12-06

## TL;DR

`/etc/nixos` is the **MagicBOTAlex/nixos-botsnap** repo (`main`, tracking
`origin/main`). CozetteVector-nerd is now a system font, WezTerm is configured to
use it, and the firmware-path lookup was fixed. These changes are committed and
pushed.

**Do not rebuild the kernel on the laptop.** The laptop always evaluates the
native kernel (`lf2zmi1w…`), which is never cached. The running kernel
(`qx9kj8g8…`) is our patched kernel **cross-built on the desktop**. Build from
the desktop using the locked `snapdragon` input (`b57dd54`, same as running) and
copy the result over; then activate it here (same kernel, no reboot).

## Repo state

- Remote: `https://github.com/MagicBOTAlex/nixos-botsnap.git`
- Branch: `main` -> `origin/main`
- Committed/pushed: system-wide Cozette font, WezTerm font, `home.nix` cleanup,
  `modules/firmware.nix` lazy `if/else` fix.
- `hosts/` was removed after confirming nothing under `/etc/nixos` references it.
  It was leftover from the old `nixos-laptop` tree; recoverable from reflog /
  `MagicBOTAlex/nixos-laptop` if ever needed.

## What changed

1. `modules/packages.nix` — install CozetteVector-nerd **system-wide**:
   ```nix
   fonts.packages = [
     (pkgs.runCommand "cozette-vector-nerd" {
       src = pkgs.fetchurl {
         url = "https://static.deprived.dev/CozetteVector-nerd.ttf";
         hash = "sha256-ARPAIDFCUOHnlMywNBA6jagEiKxprXK9MtW/z4z1pfU=";
       };
     } ''
       mkdir -p $out/share/fonts/truetype
       cp $src $out/share/fonts/truetype/CozetteVector-nerd.ttf
     '')
   ];
   ```
   Verified: `config.fonts.packages` contains `cozette-vector-nerd`.
2. `home/homeModules/wezterm.nix` — added
   `config.font = wezterm.font("CozetteVector-nerd")` (the running
   `~/.config/wezterm/wezterm.lua` only had `font_size`).
3. `home/home.nix` — removed the stale commented `home.file` font block.
4. `modules/firmware.nix` — replaced
   `builtins.filter builtins.pathExists [ /home/botsnap/... /home/botmain/... ]`
   with a lazy `if/else`. The old form stat'ed `/home/botmain/Downloads` (`0700`,
   uid 1000) and failed with `Permission denied` when building as `botsnap`.

## Kernel / input facts

- Running kernel:
  `/nix/store/qx9kj8g8ikl1409ba5wrx81aa2kvma41-linux-aarch64-unknown-linux-gnu-7.3.3/Image`
  — our **patched kernel cross-built on the desktop**, not Tokor0's cached
  unpatched kernel.
- `kernel/build-pkgs.nix` selects the cross set only when evaluated with
  `--impure` on x86_64. On the laptop it always selects native, so it wants
  `/nix/store/lf2zmi1w7yrpk7kfr8l1adgai269gxgn-linux-7.3.3` and compiles from
  scratch. **Never do this on the laptop.**
- The private `snapdragon` input needs no clone. `gh` is logged in:
  ```sh
  nix build --option access-tokens "github.com=$(gh auth token)" …
  ```
  Never use `~/projects/snapdragon-nix` (stale squashed history, missing
  `aspire.speakerVi`).

## Deploy flow

1. Desktop session builds `.#botsnap` from the locked `snapdragon` input
   (`b57dd54`, same as running) using the access-token option above.
2. Desktop copies the resulting system path to the laptop.
3. Activate on the laptop:
   ```sh
   sudo nix-env -p /nix/var/nix/profiles/system --set <path>
   sudo <path>/bin/switch-to-configuration switch
   ```
   Same kernel (`qx9kj8g8…`), so no reboot.

This is **not** the old `purwa-nix2/tools/deploy` flow.

## Optional (propose only)

Let the laptop evaluate the cross kernel and use the desktop as a remote
x86_64 builder, so future laptop-side rebuilds stay incremental and avoid the
native kernel compile.

## Do not

- Do not make `MagicBOTAlex/snapdragon-nix` public; that is the owner's decision.
- Do not rebuild the kernel natively on the laptop.
- Do not use the stale `~/projects/snapdragon-nix` checkout.

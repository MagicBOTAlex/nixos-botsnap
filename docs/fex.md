# FEX-Emu on botsnap

FEX lets this aarch64 machine run x86_64 Linux binaries. `modules/fex.nix`
installs `fex` and registers the kernel binfmt handler, so any x86-64 ELF is
executed through FEX.

## Rootfs

FEX needs an x86-64 root filesystem. Fetch one (needs `squashfs-tools` in
`PATH`):

```sh
FEXRootFSFetcher -y -x --distro-name=fedora --distro-list-first --force-ui=tty
```

Installed rootfs trees live in `~/.local/share/fex-emu/RootFS/`
(Fedora 44 and Ubuntu 24.04 are both present) and `~/.config/fex-emu/Config.json`
points at the default one.

Checked 2026-12-06: a static x86-64 busybox, a dynamically linked x86-64 `hello`
(Nix closure copied over) and an x86-64 Python 3.14 all run through the binfmt
handler. A Python integer loop took 0.55 s under FEX against 0.31 s native.
In `FEXBash`, bare command names still resolve to the native NixOS tools via `PATH`
and `/etc` is the host's; the rootfs supplies the x86 libraries, it is not a chroot.

Run something:

```sh
~/.local/share/fex-emu/RootFS/Fedora_44/usr/bin/uname -m     # x86_64
```

Inside a chroot, the binfmt interpreter wrapper lives in `/nix`, so bind-mount
`/nix` (plus `/run` for the FEXServer socket, `/dev`, `/proc`, `/sys`) into the
rootfs first.

## Spotify

Spotify has no aarch64 build; the x86_64 client is installed inside the Fedora
rootfs (deps: `gtk3`, `nss`, `alsa-lib`, `libayatana-appindicator-gtk3`, …).

State:

- `spotify --version` prints `1.3.4.258.gc60b10b0946a` under FEX — the
  emulator, the loader and the libraries all work.
- The GUI does not start yet. GTK loads its SVG icons through glycin, which
  spawns a `bwrap --unshare-all` sandbox; under FEX that helper exits
  immediately, so GTK aborts. Separately, FEX's server socket is named after
  the uid, which mismatches when the client runs as root inside a chroot.

Options if this is picked up again: try `box64` with the same rootfs, try the
Ubuntu 24.04 rootfs (different GTK/glycin), or use a native client
(`ncspot`/`spotifyd`).

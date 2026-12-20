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

Spotify no longer goes through FEX. The x86_64 client from nixpkgs crashes under FEX
after one or two minutes: a SEGV inside FEX itself, and a helper process killing
itself. x86 Chromium runs fine under FEX with the same flags, and Spotify runs fine
under qemu-user and natively on x86_64, so it is a FEX bug.

`modules/spotify.nix` runs it under box64 instead. box64 translates only Spotify's own
code and hands calls into GTK, GL, X11, NSS and so on to the native aarch64
libraries, so GPU acceleration works (native Mesa, freedreno). The launcher registers
box64 as the x86_64 handler in a private binfmt_misc mount (user + mount namespace),
so FEX stays the handler for everything else.

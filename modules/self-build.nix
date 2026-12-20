# Rebuilding on the laptop itself: `nrb` (switch), `nrb boot`, `nrb test`, `nrb build`.
#
# Token: the platform input (snapdragon-nix) is a private GitHub repo, so nix needs a
# token to fetch it. It is not in the config (that would put it in the world-readable
# store): nix includes /etc/nix/access-tokens.conf, a root-only file created once with
#   echo "access-tokens = github.com=$(gh auth token)" | sudo tee /etc/nix/access-tokens.conf
#   sudo chmod 600 /etc/nix/access-tokens.conf
# `!include` ignores a missing file.
#
# Kernel: built on the laptop, the kernel is a native build that no binary cache has.
# When the desktop is reachable, nrb evaluates the cross-compiled kernel instead
# (SNAPDRAGON_CROSS=1, see snapdragon-nix kernel/build-pkgs.nix): those are the very
# derivations the desktop builds, so with the desktop as a remote x86_64 builder the
# kernel and its modules are copied from it, not compiled. SNAPDRAGON_CCACHE=1 as well,
# because the desktop builds with it (it changes the kernel derivation): without it
# nrb would ask for a kernel the desktop never built and compile it again. When the desktop is not
# reachable, nrb builds natively; the first build after a kernel change then compiles
# the kernel here (tens of minutes) and later rebuilds reuse it.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, ... }:
    let
      key = "/home/botsnap/.ssh/id_ed25519";
      nrb = pkgs.writeShellApplication {
        name = "nrb";
        runtimeInputs = [ pkgs.openssh pkgs.coreutils ];
        text = ''
          action=''${1:-switch}; shift || true
          builder=""
          for host in ''${NRB_BUILDER:-botmain@198.222.0.4 botmain@192.168.50.58}; do
            if timeout 6 ssh -o BatchMode=yes -o ConnectTimeout=4 -i ${key} "$host" true 2>/dev/null; then
              builder=$host; break
            fi
          done
          if [ -n "$builder" ] && [ -z "''${NRB_NATIVE:-}" ]; then
            echo "nrb: $builder reachable: kernel and modules come from it (cross build)"
            exec sudo env SNAPDRAGON_CROSS=1 SNAPDRAGON_CCACHE=1 nixos-rebuild "$action" --flake /etc/nixos --impure --fallback \
              --option builders "ssh-ng://$builder x86_64-linux ${key} 16 1 big-parallel,kvm,nixos-test - -" \
              --option builders-use-substitutes true "$@"
          fi
          echo "nrb: no desktop: native build (after a kernel change this compiles the kernel here)"
          exec sudo nixos-rebuild "$action" --flake /etc/nixos --impure --fallback "$@"
        '';
      };
    in
    {
      nix.extraOptions = ''
        !include /etc/nix/access-tokens.conf
      '';
      environment.systemPackages = [ nrb ];
      # root (nix-daemon) connects to the desktop as a builder
      programs.ssh.knownHosts.desktop = {
        hostNames = [ "198.222.0.4" "192.168.50.58" ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJo5e/axSRrqz9D6mX+ytOJ0fiBayjsNglyZmjXki63f";
      };
    };
}

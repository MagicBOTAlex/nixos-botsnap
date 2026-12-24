{ pkgs, lib, ... }:
let
  toggles = import ./toggles.nix;
in
{
  imports = [
    ./modules/nvim.nix
    ./modules/fish.nix
    ./modules/ai-usage.nix
    ./configs/plasma6.nix
    ./configs/sharedPlasma.nix
    ./configs/mineIcons.nix
    ./homeModules/btop.nix
    ./homeModules/wezterm.nix
    ./homeModules/ptyxis.nix

  ]
  ++ lib.optional (toggles.vscode.enable or false) ./homeModules/vscode.nix;

  # packages only for this user
  home.packages = with pkgs; [
    comma
    nix-index
    # kvm-ok shim (cpu-checker has no aarch64 build; this checks /dev/kvm
    # access and reports host KVM state).
    (writeShellScriptBin "kvm-ok" ''
      if [ ! -e /dev/kvm ]; then
        echo "INFO: /dev/kvm does not exist"
        echo "HINT: sudo modprobe kvm"
        echo "KVM acceleration can NOT be used"
        exit 1
      fi
      echo "INFO: /dev/kvm exists"
      if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
        echo "INFO: /dev/kvm is readable and writable"
      else
        echo "INFO: /dev/kvm is NOT writable for this user (kvm group?)"
      fi
      echo "INFO: host kernel: $(uname -r) ($(uname -m))"
      if dmesg 2>/dev/null | grep -qm1 "in_el2=1"; then
        echo "INFO: EL2 detected (in_el2=1 in kernel log)"
      fi
      echo "KVM acceleration can be used"
    '')
  ];

  # env variables for this user
  home.sessionVariables = {
    EDITOR = "nvim"; # use nvim as editor
  };

  home.stateVersion = "25.11";

  fonts.fontconfig.enable = true;
}

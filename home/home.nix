{ pkgs, lib, ... }:
let
  toggles = import ./toggles.nix;
in
{
  imports = [
    ./modules/nvim.nix
    ./modules/fish.nix
    ./configs/plasma6.nix
    ./configs/sharedPlasma.nix
    ./homeModules/btop.nix
    ./homeModules/wezterm.nix

  ]
  ++ lib.optional (toggles.vscode.enable or false) ./homeModules/vscode.nix;

  # packages only for this user
  home.packages = [ ];

  # env variables for this user
  home.sessionVariables = {
    EDITOR = "nvim"; # use nvim as editor
  };

  home.stateVersion = "25.11";

  # home.file.".local/share/fonts/CozetteVector-nerd.ttf".source =
  #   builtins.fetchurl "https://deprived.dev/assets/CozetteVector-nerd.ttf";

  fonts.fontconfig.enable = true;
}

{
  description = "botsnap — personal NixOS configuration for the Acer Aspire 14 AI";

  inputs = {
    # Hardware platform (kernel, DTB, firmware, drivers).
    # Hardware platform. Local builds override this (private for now):
    #   --override-input snapdragon path:/home/botsnap/projects/snapdragon-nix
    snapdragon.url = "github:MagicBOTAlex/snapdragon-nix";
    nixpkgs.follows = "snapdragon/nixpkgs";

    # Newer packages on demand (pkgs.unstable.<name>, nix shell nixpkgs-unstable#<name>);
    # the system itself stays on the platform's pinned nixpkgs.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Spotify theming (modules/spotify.nix)
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Mineboot: Minecraft-themed Plymouth splash + SDDM theme (modules/mineboot.nix)
    minemouth = {
      url = "github:nikp123/minecraft-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    minesddm = {
      url = "github:Davi-S/sddm-theme-minesddm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Ptyxis fork with wezterm-like key handling and inline images, plus a
    # patched VTE for OSC 52 clipboard and iTerm2/Kitty images.
    ptyxis.url = "github:MagicBOTAlex/ptyxis-extended";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}

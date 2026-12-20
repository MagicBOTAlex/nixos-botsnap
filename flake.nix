{
  description = "botsnap — personal NixOS configuration for the Acer Aspire 14 AI";

  inputs = {
    # Hardware platform (kernel, DTB, firmware, drivers).
    snapdragon.url = "path:../snapdragon";
    nixpkgs.follows = "snapdragon/nixpkgs";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}

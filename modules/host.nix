{ config, inputs, ... }:
{
  flake.nixosConfigurations.botsnap = inputs.nixpkgs.lib.nixosSystem {
    system = "aarch64-linux";
    modules = [
      inputs.snapdragon.nixosModules.aspire14
      config.nixos.modules.botsnap

      inputs.home-manager.nixosModules.default
      {
        # Move files it wants to manage out of the way instead of failing.
        home-manager.backupFileExtension = "hm-backup";
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.extraSpecialArgs = { inherit inputs; };
        home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];
        home-manager.users.botsnap = import ../home/home.nix;
      }
    ];
  };
}

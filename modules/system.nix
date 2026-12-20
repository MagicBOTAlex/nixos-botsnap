# Host identity and system-wide policy.
{ config, ... }:
{
  config.nixos.modules.botsnap = {
    networking.hostName = "botsnap";

    time.timeZone = "Europe/Copenhagen";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_NUMERIC = "C.UTF-8";
      LC_TIME = "en_DK.UTF-8";
      LC_MEASUREMENT = "en_DK.UTF-8";
      LC_PAPER = "en_DK.UTF-8";
      LC_MONETARY = "en_DK.UTF-8";
      LC_ADDRESS = "en_DK.UTF-8";
      LC_TELEPHONE = "en_DK.UTF-8";
      LC_NAME = "en_DK.UTF-8";
    };

    console.keyMap = "dk-latin1";

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
    nixpkgs.config.allowUnfree = true;
  };
}

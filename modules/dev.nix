# Dev toolchains from the old configuration.
{ config, ... }:
{
  config.nixos.modules.botsnap =
    { pkgs, lib, ... }:
    let
      wanted = with pkgs; [
        (python3.withPackages (p: with p; [
          pandas
          requests
          spotipy
          python-dotenv
          fastapi
          uvicorn
        ]))
        nodejs_22
        serve
        yarn
        ripgrep
        tree-sitter
        clang
        gcc
        godot-mono
        dotnet-sdk_10
        csharpier
        esptool
      ];
      available = p: lib.meta.availableOn pkgs.stdenv.hostPlatform p;
    in
    {
      environment.systemPackages = lib.filter available wanted;

      services.udev.packages = [ pkgs.platformio-core.udev ];

      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          stdenv.cc.cc
          zlib
          openssl
          libgcc
        ];
      };

      programs.mosh.enable = true;
    };
}

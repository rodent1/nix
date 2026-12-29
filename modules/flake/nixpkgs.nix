{
  config,
  inputs,
  lib,
  ...
}:
let
  additions =
    final: prev: lib.mapAttrs (_: recipe: final.callPackage recipe { }) config.internal.packageRecipes;

  unstable = final: prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
      overlays = [ ];
    };
  };
in
{
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          additions
          unstable
        ];
        config.allowUnfree = true;
      };
    };
}

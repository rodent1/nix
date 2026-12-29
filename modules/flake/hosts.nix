{
  config,
  inputs,
  lib,
  withSystem,
  ...
}:
let
  sharedHomeModules = [
    inputs.luciole.homeModules.default
    inputs.nix-index-database.homeModules.nix-index
    inputs.noctalia.homeModules.default
    inputs.rex.homeManagerModules.default
    inputs.umbriel.homeModules.default
  ];

  mkHost =
    hostname:
    { system }:
    withSystem system (
      { pkgs, ... }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit pkgs system;
        modules = [
          {
            nixpkgs.hostPlatform = system;
            networking.hostName = lib.mkDefault hostname;
          }
          inputs.home-manager.nixosModules.home-manager
          inputs.nix-index-database.nixosModules.nix-index
          # Inert until a host sets wsl.enable; imported everywhere so the option always exists.
          inputs.nixos-wsl.nixosModules.default
          # The noctalia and umbriel modules select the same packages as their
          # Home Manager modules above, instead of the nixpkgs versions.
          inputs.noctalia.nixosModules.default
          inputs.opnix.nixosModules.default
          inputs.razer-dock-battery.nixosModules.default
          inputs.umbriel.nixosModules.default
          {
            home-manager = {
              sharedModules = sharedHomeModules;
              useUserPackages = true;
              useGlobalPkgs = true;
              users.stianrs = {
                imports = [
                  config.internal.homeModules.default
                  config.internal.homeModules.stianrs
                ];
              };
            };
          }
          config.internal.nixosModules.default
          config.internal.nixosModules.${hostname}
        ];
      }
    );
in
{
  flake.nixosConfigurations = lib.mapAttrs mkHost config.internal.hosts;
}

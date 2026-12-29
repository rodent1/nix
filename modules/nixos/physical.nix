# What a physical host needs whether or not it has a desktop session. On a WSL
# host, Windows and NixOS-WSL take care of all of this.
{
  internal.nixosModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = lib.mkIf (!config.wsl.enable) {
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

        networking.networkmanager.enable = true;

        # Neither physical host has a swap device.
        zramSwap.enable = true;

        security.sudo.wheelNeedsPassword = false;
      };
    };
}

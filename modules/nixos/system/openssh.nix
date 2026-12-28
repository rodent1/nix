{
  internal.nixosModules.default =
    { config, lib, ... }:
    {
      config = {
        services.openssh = {
          # A WSL host is reached through Windows, and NixOS-WSL disables the firewall.
          enable = !config.wsl.enable;
          openFirewall = true;
          # Don't allow home-directory authorized_keys
          authorizedKeysFiles = lib.mkForce [ "/etc/ssh/authorized_keys.d/%u" ];
          settings = {
            # Harden
            PasswordAuthentication = false;
            PermitRootLogin = "no";
            # Automatically remove stale sockets
            StreamLocalBindUnlink = "yes";
            # Allow forwarding ports to everywhere
            GatewayPorts = "clientspecified";
          };

        };

      };
    };
}

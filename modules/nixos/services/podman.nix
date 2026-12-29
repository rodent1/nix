{
  internal.nixosModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      podman = lib.getExe config.virtualisation.podman.package;
    in
    {
      config = {
        virtualisation = {
          podman = {
            enable = true;

            dockerCompat = true;

            # and add dns
            defaultNetwork.settings = {
              dns_enabled = true;
            };
          };

          oci-containers = {
            backend = "podman";
          };
        };

        environment.systemPackages = with pkgs; [
          podman-tui
          podman-compose
        ];

        # NixOS defines this timer without a schedule when autoPrune is off, and
        # systemd refuses to start it.
        systemd.timers.podman-prune.enable = false;

        # Containers run rootless, and autoPrune only cleans root's storage.
        home-manager.users.stianrs.systemd.user = {
          services.podman-prune = {
            Unit.Description = "Prune unused Podman resources";
            Service = {
              Type = "oneshot";
              # `system prune` removes stopped pods of any age, despite the filter.
              ExecStart = map (resource: "${podman} ${resource} --force --filter until=168h") [
                "container prune"
                "image prune --all"
                "network prune"
              ];
            };
          };
          timers.podman-prune = {
            Unit.Description = "Prune unused Podman resources weekly";
            Timer = {
              OnCalendar = "weekly";
              Persistent = true;
            };
            Install.WantedBy = [ "timers.target" ];
          };
        };
      };
    };
}

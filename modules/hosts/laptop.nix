{
  internal.hosts.laptop = {
    system = "x86_64-linux";
  };

  internal.nixosModules.laptop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ ./_hardware/laptop.nix ];

      config = lib.mkMerge [
        {
          services.xserver.videoDrivers = [ "modesetting" ];
          hardware.graphics = {
            enable = true;
            extraPackages = with pkgs; [
              intel-media-driver
              vpl-gpu-rt
            ];
          };

          environment.sessionVariables = {
            LIBVA_DRIVER_NAME = "iHD";
          };

          programs.appimage = {
            enable = true;
            binfmt = true;
          };

          services.automatic-timezoned.enable = true;
          hardware.bluetooth.enable = true;
          # Subnet routes are accepted from the tray when travelling. At home they
          # would send NAS and Kubernetes traffic through gamer.
          services.tailscale.useRoutingFeatures = "client";

          modules = {
            desktop.enable = true;
            services.tailscale.enable = true;
          };
        }

        (lib.mkIf config.modules.desktop.enable {
          # Umbriel requires a complete, root-owned snapshot matching the connected displays.
          # Leave Pollen Settings in charge once the user opts into sharing.
          systemd.services.pollen-login.preStart =
            let
              layout = (pkgs.formats.toml { }).generate "pollen-login-outputs.toml" {
                display = [
                  {
                    name = "eDP-1";
                    monitor = "Samsung Display Corp. 0x4171 Unknown";
                    enabled = true;
                    width = 2880;
                    height = 1800;
                    refresh_mhz = 90001;
                    x = 0;
                    y = 0;
                    transform = 0;
                    inherit (config.home-manager.users.stianrs.programs.umbriel.settings.output.eDP-1) scale;
                  }
                ];
              };
            in
            ''
              dir=/var/lib/pollen-login-appearance
              if [ ! -e "$dir/appearance" ]; then
                install -Dm644 ${layout} "$dir/outputs.toml" ||
                  echo "Could not install the default login layout, continuing without it" >&2
              fi
            '';

          home-manager.users.stianrs = {
            programs.pollen.settings = {
              idle.behavior."lock-and-suspend" = {
                enabled = true;
                timeout = 900;
                action = "lock_and_suspend";
              };

              brightness = {
                minimum_brightness = 0.003;
                monitor.eDP-1 = {
                  backend = "backlight";
                  backlight_device = "intel_backlight";
                };
              };
            };

            programs.umbriel.settings = {
              output.eDP-1 = {
                workspace_axis = "horizontal";
                scale = 1.5;
              };

              workspace = [ { name = "Discord"; } ];
            };
          };
        })
      ];
    };
}

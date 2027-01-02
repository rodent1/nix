{
  internal.hosts.gamer = {
    system = "x86_64-linux";
  };

  internal.nixosModules.gamer =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      opnix = config.services.onepassword-secrets;
    in
    {
      imports = [ ./_hardware/gamer.nix ];

      config = lib.mkMerge [
        {
          services.onepassword-secrets = {
            secrets.t3SshKey = {
              reference = "op://dotfiles/Agent Git signing/private key?ssh-format=openssh";
              owner = "stianrs";
              group = "stianrs";
            };
            secrets.t3ServiceAccountToken.reference = "op://dotfiles/T3 Code/OP_SERVICE_ACCOUNT_TOKEN";

            templates.t3ServiceEnv = {
              path = "t3-service.env";
              owner = "stianrs";
              group = "stianrs";
              content = ''
                OP_SERVICE_ACCOUNT_TOKEN=${opnix.placeholder.t3ServiceAccountToken}
                GIT_CONFIG_COUNT=1
                GIT_CONFIG_KEY_0=user.signingkey
                GIT_CONFIG_VALUE_0=${opnix.secretPaths.t3SshKey}
              '';
            };
          };

          home-manager.users.stianrs =
            { config, ... }:
            {
              # T3 reads this path on startup, including before desktop login.
              home.file.".t3/service.env".source =
                config.lib.file.mkOutOfStoreSymlink opnix.templatePaths.t3ServiceEnv;

              programs.ssh.settings.t3Tank = {
                header = ''Match originalhost tank exec "test \"$T3_BOOT_SERVICE_UNIT\" = t3code.service"'';
                IdentityAgent = "none";
                IdentityFile = opnix.secretPaths.t3SshKey;
                IdentitiesOnly = true;
                BatchMode = true;
              };
            };

          hardware = {
            graphics = {
              enable = true;
              enable32Bit = true;
            };

            nvidia = {
              open = true;

              modesetting.enable = true;
              powerManagement.enable = true;
            };
          };

          services.xserver.videoDrivers = [ "nvidia" ];

          programs = {
            appimage = {
              enable = true;
              binfmt = true;
            };

            # The upstream T3 Code server downloads its own Chrome Headless Shell.
            nix-ld.libraries = with pkgs; [
              alsa-lib
              at-spi2-core
              dbus
              expat
              glib
              libgbm
              libx11
              libxcb
              libxcomposite
              libxdamage
              libxext
              libxfixes
              libxkbcommon
              libxrandr
              nspr
              nss
              systemd
            ];

            steam.enable = true;
          };

          services.tailscale = {
            useRoutingFeatures = "server";

            extraSetFlags = [
              "--advertise-routes=10.1.1.0/24"
              "--advertise-exit-node"
            ];
          };

          modules = {
            desktop.enable = true;
            services.tailscale.enable = true;
          };
        }

        (lib.mkIf config.modules.desktop.enable {
          services.razer-dock-battery.enable = true;

          services.displayManager.noctalia-greeter.settings.output.name = "DP-1";

          home-manager.users.stianrs = {
            home.packages = with pkgs; [
              mangohud
              nvtopPackages.nvidia
              unstable.faugus-launcher
            ];

            programs.noctalia.settings = {
              idle.behavior."lock-and-suspend" = {
                enabled = false;
                timeout = 900;
                action = "lock_and_suspend";
              };

              # DP-3 is reserved for Discord, so it gets no bar.
              bar.default.monitor.DP-3.enabled = false;
            };

            # Workspaces are per output. HDR stays off, its default.
            programs.umbriel.settings = {
              general.xwayland_primary_output = "DP-1";

              output = {
                DP-1 = {
                  mode = "2560x1440@165";
                  position = [
                    0
                    1440
                  ];
                  vrr = "fullscreen";
                  focus_at_startup = true;
                };
                DP-2 = {
                  mode = "2560x1440@144";
                  position = [
                    0
                    0
                  ];
                };
                # DP-3 is a dedicated Discord display with a single workspace.
                DP-3 = {
                  mode = "1920x1080@144";
                  position = [
                    2560
                    1189
                  ];
                  transform = "270";
                  workspaces = [ "Discord" ];
                };
              };

              workspace = [
                {
                  name = "Discord";
                  home_output = "DP-3";
                  layout.gap = 0;
                }
              ];

              window_rule = [
                # Proton names every game window steam_app_*: Steam appends the
                # app id, Faugus Launcher a non-numeric id (steam_app_faugus…),
                # under XWayland and native Wayland alike.
                {
                  match.app_id = "^steam_app_";
                  default_output = "DP-1";
                  confine_pointer = true;
                }
                {
                  match.content_type = "game";
                  default_output = "DP-1";
                }
                # Umbriel has no per-workspace decoration, so Discord itself
                # goes undecorated.
                {
                  match.app_id = "^vesktop$";
                  default_maximize_to_edges = true;
                  corner_radius = 0;
                  border_width = 0;
                  shadow = false;
                }
                {
                  match.title = "^(Battle\\.net.*)$";
                  default_floating = true;
                  focus_on_activate = false;
                }
              ];
            };
          };
        })
      ];
    };
}

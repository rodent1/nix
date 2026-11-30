{
  # Home Manager has no Umbriel module, so this declares the one option the
  # desktop session merges into. It lives in the default bundle because host
  # bundles set it under a desktop guard, which still needs the option declared.
  internal.homeModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.umbriel;
      tomlFormat = pkgs.formats.toml { };
    in
    {
      options.programs.umbriel = {
        enable = lib.mkEnableOption "the Umbriel configuration file";

        settings = lib.mkOption {
          inherit (tomlFormat) type;
          default = { };
          description = "Configuration written to {file}`$XDG_CONFIG_HOME/umbriel/config.toml`.";
        };
      };

      config = lib.mkIf cfg.enable {
        xdg.configFile."umbriel/config.toml".source =
          tomlFormat.generate "umbriel-config.toml" cfg.settings;
      };
    };

  internal.homeModules.desktop =
    { config, osConfig, ... }:
    {
      programs.umbriel = {
        enable = true;

        settings = {
          general = {
            autostart = [ "noctalia" ];
            focus_on_activate = true;
          };

          layout = {
            mode = "dwindle";
            gap = 4;
            dwindle.preserve_split = true;
          };

          appearance = {
            corner_radius = 8;
            border_width = 1;

            shadow = {
              enabled = true;
              softness = 4;
              offset_x = 0;
              offset_y = 0;
            };

            blur = {
              enabled = true;
              radius = 3;
              passes = 2;
            };
          };

          colors.shadow = "#1A1A1AEE";

          input = {
            keyboard = {
              inherit (osConfig.services.xserver.xkb) layout variant;
            };

            touchpad.natural_scroll = true;
            focus.follows_mouse = "sloppy";

            cursor = {
              theme = config.home.pointerCursor.name;
              inherit (config.home.pointerCursor) size;
            };
          };

          window_rule = [
            # Umbriel only blurs translucent windows that opt in.
            { blur = true; }
            {
              match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
              default_floating = true;
              default_floating_size_px = {
                width = 800;
                height = 600;
              };
            }
          ];
        };
      };
    };
}

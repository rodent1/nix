{
  internal.homeModules.desktop =
    { config, osConfig, ... }:
    {
      programs.umbriel = {
        enable = true;

        settings = {
          appearance.blur.radius = 3;

          input = {
            keyboard = {
              inherit (osConfig.services.xserver.xkb) layout variant;
              numlock_toggle = true;
            };

            cursor = {
              theme = config.home.pointerCursor.name;
              inherit (config.home.pointerCursor) size;
            };
          };

          layout = {
            extent_presets = [
              0.333
              0.5
              0.667
            ];
            scrolling.default_extent_fraction = 0.5;
          };

          hot_corners.top_left = {
            enabled = true;
            delay_ms = 500;
            action = "overview-open";
          };

          window_rule = [
            { blur = true; }
            {
              match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
              default_floating = true;
              default_floating_size_px = {
                width = 800;
                height = 600;
              };
            }
            {
              match.app_id = "^dev\\.noctalia\\.UmbrielShortcuts$";
              default_floating = true;
              default_floating_size_px = {
                width = 940;
                height = 640;
              };
            }
            {
              match.title = "^(Picture-in-Picture|Picture in picture)$";
              default_floating = true;
              default_maximize = false;
              default_position = {
                x = 20;
                y = 20;
                anchor = "bottom_right";
              };
            }
            {
              match.title = "^notificationtoasts_.+_desktop";
              default_position = {
                x = 0;
                y = 0;
                anchor = "bottom_right";
              };
              default_focused = false;
              default_pinned = true;
            }
          ];
        };
      };
    };
}

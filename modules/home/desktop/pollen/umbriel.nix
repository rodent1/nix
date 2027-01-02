{
  internal.homeModules.desktop =
    { config, osConfig, ... }:
    {
      programs.umbriel = {
        enable = true;

        settings = {
          # Our config replaces Pollen Session's profile. The theme appears after Desktop starts.
          include.optional.files = [ "${config.xdg.configHome}/umbriel/pollen-theme.toml" ];

          appearance = {
            prefer_no_csd = true;
            border_width = 2;
            corner_radius = 10;

            blur = {
              enabled = true;
              optimized = true;
              passes = 2;
              radius = 3;
              noise = 0.02;
              brightness = 0.9;
              contrast = 0.9;
              saturation = 1.1;
            };
          };

          input = {
            focus = {
              follows_mouse = "sloppy";
              hover_raises = false;
            };

            keyboard = {
              inherit (osConfig.services.xserver.xkb) layout variant;
              numlock_toggle = true;
            };

            touchpad = {
              natural_scroll = true;
            };

            cursor = {
              theme = config.home.pointerCursor.name;
              inherit (config.home.pointerCursor) size;
            };
          };

          layout = {
            mode = "master";
            extent_presets = [
              0.333
              0.5
              0.667
              1.0
            ];
            # New columns open at full width, inside the gaps and with borders.
            scrolling.default_extent_fraction = 1.0;
          };

          hot_corners.top_left = {
            enabled = true;
            delay_ms = 500;
            action = "overview-open";
          };

          layer_rule = [
            {
              match.namespace = "^pollen-(bar-[^\"]+|notification|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
              blur = true;
              blur_ignore_alpha = 0.6;
              blur_popups = true;
            }
            # Panels, notifications and OSDs open over windows, so they
            # blur the live content behind them. The bar and desktop widgets sit on
            # the wallpaper and keep the cached wallpaper blur.
            {
              match.namespace = "^pollen-(notification|panel|attached-panel|osd)$";
              blur_optimized = false;
            }
          ];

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
            {
              match.app_id = "^dev\\.noctalia\\.Pollen\\.Settings$";
              default_floating = true;
              default_floating_size_px = {
                width = 1020;
                height = 900;
              };
            }
          ];
        };
      };
    };
}

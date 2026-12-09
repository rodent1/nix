{
  internal.homeModules.desktop = _: {
    programs.noctalia.settings = { };

    programs.umbriel.settings = {
      general.autostart = [ "noctalia" ];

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

      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
          blur = true;
          blur_ignore_alpha = 0.6;
          blur_popups = true;
        }
        # Panels, the dock, notifications and OSDs open over windows, so they
        # blur the live content behind them. The bar and desktop widgets sit on
        # the wallpaper and keep the cached wallpaper blur.
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];

      window_rule = [
        {
          match.app_id = "^dev\\.noctalia\\.Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
      ];
    };
  };
}

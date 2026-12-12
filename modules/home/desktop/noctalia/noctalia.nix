{
  internal.homeModules.desktop = _: {
    programs.noctalia.settings = {
      bar.default = {
        start = [
          "workspaces"
        ];
        center = [
          "clock"
          "weather"
        ];
        end = [
          "notifications"
          "tray"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      location.address = "Forsand Sandnes";

      idle.behavior = {
        lock = {
          enabled = true;
          timeout = 300;
          action = "lock";
        };
        "screen-off" = {
          enabled = true;
          timeout = 330;
          action = "screen_off";
        };
      };
    };
  };
}

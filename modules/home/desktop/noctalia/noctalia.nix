{
  internal.homeModules.desktop = _: {
    programs.noctalia.settings = {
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

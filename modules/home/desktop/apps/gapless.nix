{
  internal.homeModules.desktop =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.gapless ];

      programs.umbriel.settings.window_rule = [
        {
          match.app_id = "^com\\.github\\.neithern\\.g4music$";
          default_floating = true;
        }
      ];
    };
}

{
  internal.homeModules.default = _: {
    config = {
      programs.bat = {
        enable = true;
      };

      programs.fish = {
        shellAliases = {
          cat = "bat";
        };
      };
    };
  };
}

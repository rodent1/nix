{
  internal.homeModules.default = _: {
    config = {
      programs.worktrunk = {
        enable = true;
        enableFishIntegration = true;

        settings = {
          list.branches = true;
        };
      };
    };
  };
}

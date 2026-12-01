{
  internal.nixosModules.default = {
    config = {
      catppuccin = {
        enable = true;
        autoEnable = true;
      };
    };
  };

  internal.homeModules.default = {
    config = {
      catppuccin = {
        enable = true;
        autoEnable = true;
      };
    };
  };
}

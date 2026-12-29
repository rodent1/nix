{
  internal.nixosModules.default =
    { config, lib, ... }:
    {
      config = lib.mkMerge [
        {
          time.timeZone = lib.mkDefault "Europe/Oslo";
          environment.variables = {
            LANG = lib.mkDefault "en_US.UTF-8";
          };
        }

        (lib.mkIf (!config.wsl.enable) {
          i18n.defaultLocale = "en_GB.UTF-8";
          i18n.extraLocaleSettings = {
            LC_ADDRESS = "nb_NO.UTF-8";
            LC_IDENTIFICATION = "nb_NO.UTF-8";
            LC_MEASUREMENT = "nb_NO.UTF-8";
            LC_MONETARY = "nb_NO.UTF-8";
            LC_NAME = "nb_NO.UTF-8";
            LC_NUMERIC = "nb_NO.UTF-8";
            LC_PAPER = "nb_NO.UTF-8";
            LC_TELEPHONE = "nb_NO.UTF-8";
            LC_TIME = "nb_NO.UTF-8";
          };

          console.keyMap = "no";
        })
      ];
    };
}

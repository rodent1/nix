{
  internal.nixosModules.default.services.onepassword-secrets.secrets.atuinKey = {
    reference = "op://dotfiles/Atuin/key64";
    owner = "stianrs";
    group = "stianrs";
  };

  internal.homeModules.default =
    { osConfig, ... }:
    {
      programs.atuin = {
        enable = true;
        flags = [ "--disable-up-arrow" ];

        settings = {
          sync_address = "https://sh.rodent.cc";
          key_path = osConfig.services.onepassword-secrets.secretPaths.atuinKey;
          style = "auto";
          sync.records = true;
          sync_frequency = "0";
        };
      };
    };
}

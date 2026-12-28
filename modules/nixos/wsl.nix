{
  internal.nixosModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = lib.mkIf config.wsl.enable {
        wsl = {
          defaultUser = "stianrs";

          wslConf.network.generateHosts = false;
        };

        # xdg-open detects WSL and opens links and files with the Windows default apps.
        environment.systemPackages = [ pkgs.xdg-utils ];

        # Windows tools commonly expect a conventional Linux filesystem layout
        # when launching commands inside WSL. In particular, Codex Desktop starts
        # its shell through /usr/bin/bash, which NixOS does not provide by default.
        system.activationScripts.usrbinbash = lib.stringAfter [ "usrbinenv" ] ''
          ln -sfn ${pkgs.bashInteractive}/bin/bash /usr/bin/bash
        '';
      };
    };
}

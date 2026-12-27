{
  internal.homeModules.desktop =
    { lib, pkgs, ... }:
    let
      t3code = pkgs.unstable.t3code.override {
        enableCodex = false;
        enableClaude = false;
      };
    in
    {
      # Leave the t3 CLI and its completions to the upstream installation.
      home.packages = [
        (pkgs.linkFarm "t3code-desktop" {
          "bin/t3code-desktop" = lib.getExe t3code;
          "share/applications" = "${t3code}/share/applications";
          "share/icons" = "${t3code}/share/icons";
        })
      ];
    };
}

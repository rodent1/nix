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
          "share/icons" = "${t3code}/share/icons";
        })
      ];

      # AppManager's user-local t3code.desktop shadows the nixpkgs entry.
      xdg.desktopEntries.t3code-nix = {
        name = "T3 Code (Nix)";
        exec = "${lib.getExe t3code} %U";
        icon = "t3code";
        categories = [ "Development" ];
        mimeType = [ "x-scheme-handler/t3code" ];
        settings.StartupWMClass = "com.t3tools.T3Code";
      };
    };
}

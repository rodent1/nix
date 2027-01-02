{
  config,
  inputs,
  lib,
  ...
}:
let
  hosts = config.flake.nixosConfigurations;

  sessionMatches =
    enabled: host:
    let
      system = host.config;
      home = system.home-manager.users.stianrs;
    in
    builtins.all (value: value == enabled) [
      (lib.elem inputs.pollen.packages.${system.nixpkgs.hostPlatform.system}.pollen-session
        system.services.displayManager.sessionPackages
      )
      system.programs.umbriel.enable
      system.services.displayManager.pollen-login.enable
      home.programs.pollen.enable
      home.programs.umbriel.enable
      home.services.xembed-sni-proxy.enable
    ];

  # Both profiles must use the same desktop and compositor, including
  # when nixpkgs offers a different version of Umbriel.
  packagesMatch =
    host:
    let
      system = host.config;
      home = system.home-manager.users.stianrs.programs;
    in
    home.pollen.package != null
    && lib.elem home.pollen.package system.environment.systemPackages
    && system.programs.umbriel.package == home.umbriel.package;

  headless =
    host:
    host.extendModules {
      modules = [ { modules.desktop.enable = lib.mkForce false; } ];
    };
  headlessGamer = headless hosts.gamer;
  headlessLaptop = headless hosts.laptop;

  # Forcing the derivation path runs the NixOS assertions. seq drops the path,
  # so the check never depends on building the host.
  evaluates = host: builtins.seq host.config.system.build.toplevel.drvPath true;

  desktopWork = hosts.work.extendModules {
    modules = [ { modules.desktop.enable = true; } ];
  };
in
{
  perSystem = { pkgs, ... }: {
    checks.desktop =
      assert lib.assertMsg (sessionMatches true hosts.gamer) "gamer desktop session is incomplete";
      assert lib.assertMsg (sessionMatches true hosts.laptop) "laptop desktop session is incomplete";
      assert lib.assertMsg (packagesMatch hosts.gamer)
        "gamer must use the same Pollen Desktop and Umbriel packages in NixOS and Home Manager";
      assert lib.assertMsg (packagesMatch hosts.laptop)
        "laptop must use the same Pollen Desktop and Umbriel packages in NixOS and Home Manager";
      assert lib.assertMsg (sessionMatches false hosts.work)
        "work unexpectedly enables a desktop session";
      assert lib.assertMsg (sessionMatches false headlessGamer)
        "disabling the desktop on gamer leaves session configuration enabled";
      assert lib.assertMsg (sessionMatches false headlessLaptop)
        "disabling the desktop on laptop leaves session configuration enabled";
      # A physical host must stay installable without a desktop session.
      assert evaluates headlessGamer;
      assert evaluates headlessLaptop;
      assert lib.assertMsg (builtins.any (
        entry: !entry.assertion && entry.message == "modules.desktop.enable is not supported on WSL hosts."
      ) desktopWork.config.assertions) "desktop enablement on WSL must be rejected";
      # Validate the merged TOML, including host and app contributions.
      pkgs.runCommand "desktop-configuration-check" { } ''
        ${lib.concatMapStrings
          (
            host:
            let
              home = host.config.home-manager.users.stianrs;
            in
            ''
              ${lib.getExe' host.config.programs.umbriel.package "umbriel"} config validate \
                -c ${home.xdg.configFile."umbriel/config.toml".source}
              ${lib.getExe home.programs.pollen.package} config validate \
                ${home.xdg.configFile."pollen/config.toml".source}
            ''
          )
          [
            hosts.gamer
            hosts.laptop
          ]
        }
        touch $out
      '';
  };
}

{ config, inputs, ... }:
let
  desktopHome = config.internal.homeModules.desktop;
in
{
  internal.nixosModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.modules.desktop;
      pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      options.modules.desktop.enable = lib.mkEnableOption "the Pollen desktop session";

      config = lib.mkMerge [
        {
          assertions = [
            {
              assertion = cfg.enable -> !config.wsl.enable;
              message = "modules.desktop.enable is not supported on WSL hosts.";
            }
          ];
        }
        (lib.mkIf cfg.enable {
          # Hosts without the desktop session never import the desktop bundle,
          # so its Home Manager modules need no guard of their own.
          home-manager.users.stianrs.imports = [ desktopHome ];

          environment.systemPackages = [
            pollen.pollen-session
            pollen.pollen-desktop
            pollen.pollen-settings
            pollen.luciole
          ]
          # Enchant finds these through XDG_DATA_DIRS; Firefox only through DICPATH.
          ++ (with pkgs.hunspellDicts; [
            en_GB-ise
            nb_NO
          ]);

          # Set through PAM so apps launched by the compositor inherit it, not just shells.
          environment.sessionVariables.DICPATH = "/run/current-system/sw/share/hunspell";

          programs.umbriel = {
            enable = true;
            package = pollen.umbriel;
            portalPackage = pollen.xdg-desktop-portal-umbriel;
          };

          # Pollen Session starts the shell and Polkit agent once Umbriel is ready.
          systemd.packages = [ pollen.pollen-session ];
          xdg.portal = {
            configPackages = [ pollen.pollen-session ];
            # Umbriel's preferred backends do not implement the Secret portal.
            config.umbriel."org.freedesktop.impl.portal.Secret" = "gnome-keyring";
            extraPortals = [
              pollen.pollen-desktop
              pollen.luciole
            ];
          };

          hardware.graphics.enable = true;
          hardware.bluetooth.enable = true;

          fonts.enableDefaultPackages = true;
          fonts.fontconfig = {
            enable = true;
            useEmbeddedBitmaps = true;
            defaultFonts = {
              monospace = [ "Noto Mono" ];
              sansSerif = [ "Noto Sans" ];
              serif = [ "Noto Serif" ];
            };
          };
          fonts.packages = with pkgs; [
            corefonts
            fira-code
            fira-code-symbols
            font-awesome
            inter
            liberation_ttf
            material-symbols
            monaspace
            nerd-fonts.jetbrains-mono
            nerd-fonts.symbols-only
            noto-fonts
            roboto
          ];

          services = {
            # PAM unlocks the keyring and Umbriel runs its XDG autostart entries.
            gnome.gnome-keyring.enable = true;

            displayManager = {
              defaultSession = "pollen";
              sessionPackages = [ pollen.pollen-session ];
              pollen-login = {
                enable = true;
                keyring = "gnome";
              };
            };

            pipewire = {
              enable = true;
              alsa.enable = true;
              alsa.support32Bit = true;
              pulse.enable = true;
            };

            xserver.xkb = {
              layout = "no";
              variant = "nodeadkeys";
            };

            gvfs.enable = true;
            tumbler.enable = true;
            udisks2.enable = true;
            upower.enable = true;
            power-profiles-daemon.enable = lib.mkIf (!config.services.tuned.enable) true;
          };

          security.rtkit.enable = true;
          # Let stianrs share appearance and display layout with the greeter.
          security.polkit.extraConfig = ''
            polkit.addRule(function(action, subject) {
              if (subject.local && subject.active && subject.user === "stianrs" &&
                  (action.id === "dev.noctalia.pollen.greeter.configure" ||
                   action.id === "dev.noctalia.pollen.greeter.disable")) {
                return polkit.Result.YES;
              }
            });
          '';
        })
      ];
    };
}

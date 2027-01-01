{
  internal.homeModules.default =
    {
      pkgs,
      ...
    }:
    {
      config = {
        programs.fish = {
          enable = true;

          plugins = [
            {
              name = "fzf-fish";
              inherit (pkgs.fishPlugins.fzf-fish) src;
            }
            {
              name = "bass";
              inherit (pkgs.fishPlugins.bass) src;
            }
          ];
          shellInit = ''
            fish_add_path --global --prepend $HOME/.local/bin $HOME/.cargo/bin
          '';

          interactiveShellInit = ''
            # fzf-fish
            set -gx fzf_preview_dir_cmd eza --all --color=always
          '';

          # `--cmd cd` names zoxide's commands `cd` and `cdi`; keep the default names too.
          shellAliases = {
            z = "cd";
            zi = "cdi";
          };

          functions = {
            fish_greeting = {
              description = "Set the fish greeting";
              body = builtins.readFile ./_config/functions/fish_greeting.fish;
            };

            nh = {
              description = "Run nh, then reboot-check after a local os switch or boot";
              body = builtins.readFile ./_config/functions/nh.fish;
            };

            reboot-check = {
              description = "Check whether the latest system activation needs a reboot";
              body = builtins.readFile ./_config/functions/reboot-check.fish;
            };

            tempdir = {
              description = "Change to a new temporary directory";
              body = builtins.readFile ./_config/functions/tempdir.fish;
            };
          };
        };

        programs.zoxide = {
          enable = true;
          options = [ "--cmd cd" ];
        };
      };
    };
}

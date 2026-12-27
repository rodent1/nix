# 1Password provides the SSH agent and commit signer. With a desktop session
# the 1Password app runs locally and serves its agent socket; on a WSL host
# the Windows app does, reached through its .exe tools.
{
  internal.nixosModules.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = lib.mkMerge [
        {
          programs._1password.enable = true;

          services.onepassword-secrets = {
            enable = true;
            tokenFile = "/etc/opnix-token";
            # Consumers read persistent files. Refreshing secrets must not restart sessions.
            systemdIntegration.enable = false;
          };
        }

        (lib.mkIf config.modules.desktop.enable {
          programs._1password-gui = {
            enable = true;
            # Certain features, including CLI integration and system authentication support,
            # require enabling PolKit integration on some desktop environments (e.g. Plasma).
            polkitPolicyOwners = [ "stianrs" ];
          };
        })

        (lib.mkIf config.wsl.enable {
          services.onepassword-secrets.secrets.onepassToken = {
            reference = "op://dotfiles/1password/OP_SERVICE_ACCOUNT_TOKEN";
            owner = "stianrs";
            group = "stianrs";
          };

          home-manager.users.stianrs = {
            programs.fish.functions.op = {
              body = ''
                env OP_SERVICE_ACCOUNT_TOKEN="$(cat ${config.services.onepassword-secrets.secretPaths.onepassToken})" ${pkgs._1password-cli}/bin/op $argv
              '';
            };

            programs.fish.shellAliases = {
              ssh = "ssh.exe";
              "ssh-add" = "ssh-add.exe";
            };

            programs.git.settings = {
              core.sshCommand = "ssh.exe";
              gpg.ssh.program = "op-ssh-sign-wsl.exe";
            };
          };
        })
      ];
    };

  internal.homeModules.desktop =
    { config, ... }:
    {
      xdg.configFile."1Password/ssh/agent.toml".text = ''
        [[ssh-keys]]
        item = "Personal"
        vault = "dotfiles"
      '';

      home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";

      programs.ssh.settings."*".identityAgent = "~/.1password/agent.sock";

      programs.umbriel.settings = {
        general.autostart = [ "1password --silent" ];

        window_rule = [
          {
            match.app_id = "^com.onepassword.OnePassword$";
            default_focused = true;
            default_floating = true;
            default_floating_size_px = {
              width = 1080;
              height = 920;
            };
          }
        ];
      };
    };
}

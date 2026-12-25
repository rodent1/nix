# Mounts the personal files share from the NAS on first access.
{
  internal.nixosModules.default =
    {
      config,
      lib,
      ...
    }:
    let
      user = config.users.users.stianrs;
      group = config.users.groups.${user.group};
      opnix = config.home-manager.users.stianrs.programs.onepassword-secrets;
    in
    {
      config = lib.mkIf (!config.wsl.enable) {
        home-manager.users.stianrs.programs.onepassword-secrets = {
          secrets.personalSharePassword = {
            reference = "op://dotfiles/truenas-personal/password";
            path = ".config/personal-share/password";
          };

          # mount.cifs only reads the password from a key=value file.
          templates.personalShareCredentials = {
            path = ".config/personal-share/credentials";
            content = ''
              username=personal
              password=${opnix.placeholder.personalSharePassword}
            '';
          };
        };

        fileSystems."/media/personal" = {
          # An address rather than a name, so it also resolves over Tailscale.
          device = "//10.1.1.15/personal";
          fsType = "cifs";
          options = [
            "credentials=${opnix.templatePaths.personalShareCredentials}"
            "vers=3.1.1"
            # Refuse to connect without SMB encryption.
            "seal"
            "uid=${toString user.uid}"
            "gid=${toString group.gid}"
            "file_mode=0600"
            "dir_mode=0700"
            "mfsymlinks"
            "nosuid"
            "nodev"
            # Give up sooner than the default when the laptop leaves the network.
            "echo_interval=10"
            "noauto"
            "nofail"
            "x-systemd.automount"
            "x-systemd.idle-timeout=10min"
            "x-systemd.mount-timeout=10s"
          ];
        };
      };
    };
}

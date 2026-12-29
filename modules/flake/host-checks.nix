# Rules that no single module can guarantee, because upstream defaults or
# another module can break them without an evaluation error.
{ config, lib, ... }:
let
  hosts = lib.mapAttrs (_: host: host.config) config.flake.nixosConfigurations;

  wslHosts = lib.filterAttrs (_: host: host.wsl.enable) hosts;
  physicalHosts = lib.filterAttrs (_: host: !host.wsl.enable) hosts;

  check =
    selected: rules:
    lib.concatLists (
      lib.mapAttrsToList (
        name: host:
        lib.mapAttrsToList (rule: _: "${name}: ${rule}") (lib.filterAttrs (_: holds: !holds host) rules)
      ) selected
    );

  failures =
    check wslHosts {
      "a WSL host must not run an SSH server" = host: !host.services.openssh.enable;
      "a WSL host must not run Tailscale" = host: !host.services.tailscale.enable;
      "a WSL host must not run the Rex server" =
        host: !host.home-manager.users.stianrs.services.rex.enable;
      "a WSL host must not mount the personal share" = host: !host.fileSystems ? "/media/personal";
    }
    ++ check physicalHosts {
      "NAS credentials must be readable by root only" =
        host:
        let
          opnix = host.services.onepassword-secrets;
        in
        lib.all (file: file.owner == "root" && file.group == "root") [
          opnix.secrets.personalSharePassword
          opnix.templates.personalShareCredentials
        ];
    }
    ++ check hosts {
      "secrets must be readable by their owner only" =
        host:
        let
          opnix = host.services.onepassword-secrets;
        in
        lib.all (file: file.mode == "0600") (
          lib.attrValues opnix.secrets ++ lib.attrValues opnix.templates
        );
      "the user must own the Atuin key" =
        host: host.services.onepassword-secrets.secrets.atuinKey.owner == "stianrs";
    };
in
{
  perSystem = { pkgs, ... }: {
    checks.hosts =
      assert lib.assertMsg (failures == [ ]) (lib.concatStringsSep "\n" failures);
      pkgs.runCommand "host-rules-check" { } "touch $out";
  };
}

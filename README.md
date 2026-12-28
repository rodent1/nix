![Banner](logo.png)

# ❄️ My Nix Flake Repository 🚧

This repo contains my complete system configuration for a declarative, reproducible, and minimal NixOS setup — tailored for daily development, Kubernetes home-ops, WSL2 integration and fish shell.

## ✨ Features

- ❄️ **Nix flakes**: Modular, composable, version-locked
- 🐟 **Fish shell**: Minimal `fish` shell setup and a `Starship` prompt.
- 🔐 **Secrets management**: 1Password secrets provisioned by the NixOS `opnix` service
- 🧰 **WSL2-friendly**: Tested extensively in Windows Subsystem for Linux
- 🧪 **Development modules**: Streamlined development environments for multiple languages and tools
- 🧩 **Custom packages**: Custom `nixpkgs` overlays and pkgs managed declaratively

## 🧩 Structure

The repository uses a dendritic flake-parts layout, with configuration grouped
by purpose under `modules/`.

```text
.
├── flake.nix             # Inputs and the flake-parts/import-tree bootstrap
├── flake.lock            # Locked dependencies
└── modules/
    ├── flake/            # Internal model, host assembly, nixpkgs, and treefmt
    ├── home/             # Reusable Home Manager features and the desktop bundle
    ├── hosts/            # One file per host: metadata and host bundle, plus hardware
    ├── nixos/            # Shared NixOS features
    ├── overlays/         # Private package-set overlays
    ├── packages/         # Exported packages, recipes, and generated sources
    └── users/            # Per-user NixOS accounts and Home Manager defaults
```

`flake.nix` delegates composition to flake-parts. `import-tree` automatically
imports every maintained Nix file below `modules/` as a flake-parts module.
Paths containing an underscore-prefixed segment are excluded; these hold raw
NixOS modules, package recipes and sources, assets, or application config that
must be imported explicitly.

Modules merge into the private `internal` namespace. `modules/flake/hosts.nix`
turns that model into the public `nixosConfigurations.{laptop,gamer,work}`
outputs and embeds Home Manager for `stianrs`. The concrete account and personal
Home Manager defaults live under `modules/users/stianrs/`. The default bundles apply
to every host. Each host's bundle lives in `modules/hosts/<host>.nix` and holds
both its system configuration and its host-specific home configuration.
`modules.desktop.enable` on NixOS selects the desktop session and imports the
desktop bundle only on hosts that select it. Desktop enablement on WSL is
rejected. [GLOSSARY.md](GLOSSARY.md) defines these terms.

The package overlay combines local recipes, stable aliases, and an unstable
package set. The resulting package set is shared by NixOS, Home Manager, and
the exported `packages.x86_64-linux` outputs.

## 🚀 Bootstrap

This repository contains hardware configuration for the physical `laptop` and
`gamer` hosts, plus the `work` NixOS-WSL host. Only deploy an output to its
matching machine; a new machine with different disks or hardware needs its own
host and generated hardware module first.

### Physical hosts: `laptop` or `gamer`

1. Install a minimal NixOS system from the ISO/USB installer and boot into it.
   Ensure the `stianrs` user exists and can use `sudo`.

2. Install Git temporarily and clone the repository at the path expected by
   `programs.nh.flake`:

    ```bash
    nix-shell -p git
    git clone https://github.com/rodent1/nix /home/stianrs/nix
    exit
    ```

3. Apply the matching host output. Replace `gamer` with `laptop` as
   appropriate:

    ```bash
    sudo nixos-rebuild switch \
      --flake /home/stianrs/nix#gamer \
      --option experimental-features "nix-command flakes"
    ```

4. [Provision the system token](#1password-secrets) before using services that
   depend on 1Password.

### WSL host: `work`

Install NixOS-WSL using its documented distribution/import process first. Once
the WSL instance has a working Nix installation and the `stianrs` user, clone
this repository to `/home/stianrs/nix` and apply the WSL output:

```bash
nix-shell -p git
git clone https://github.com/rodent1/nix /home/stianrs/nix
exit

sudo nixos-rebuild switch \
  --flake /home/stianrs/nix#work \
  --option experimental-features "nix-command flakes"
```

[Provision the system token](#1password-secrets) for Atuin. For interactive
use, install 1Password and 1Password CLI on Windows and make sure `op.exe`
is on the Windows PATH. Enable Windows Hello in 1Password and select
**Settings > Developer > Integrate with 1Password CLI**. In a new Fish shell,
run `op vault list` and approve the Windows prompt. Fish finds `op.exe` on the
Windows PATH without adding Windows directories to the WSL PATH.

When migrating from the CLI service account, remove the obsolete
`/var/lib/opnix/secrets/onepassToken` after verifying Windows access.
Keep `/etc/opnix-token` for the system service.

### 1Password secrets

Use a dedicated bootstrap service account with read access to `dotfiles` only.
In a private terminal on each host, set the token and refresh the files.
The token prompt echoes input. Never put the token in the flake.

```bash
sudo opnix token set
sudo systemctl restart opnix-secrets.service
sudo journalctl -u opnix-secrets.service -n 20 --no-pager
```

Check for `refresh=complete`. A missing `/etc/opnix-token` skips retrieval
without failing the service. The service manages token permissions as
`root:onepassword-secrets` with mode `0640`. Keep users out of this group.

The service refreshes persistent files under `/var/lib/opnix/secrets` at boot.
After rotating a secret, restart the service explicitly. An unchanged rebuild
may skip it. The NAS credentials stay root-only. Atuin reads a user-owned
key file. Restart long-running consumers separately.

### T3 Code on `gamer`

Store the T3 service account token in `dotfiles / T3 Code / OP_SERVICE_ACCOUNT_TOKEN`.
Opnix renders [the service environment](modules/hosts/gamer.nix) and provisions
the `dotfiles / Agent Git signing` SSH key. Home Manager links `~/.t3/service.env`
to the rendered file. T3 and its children receive the T3 token at startup.
Vault access is set in 1Password. Giving T3 read access to `dotfiles` also
exposes the other secrets in that vault.

After the first refresh or a token change, run `t3 service restart` from
outside T3 when no agent turns are running. T3 can start before the boot
refresh finishes and keep the previous environment. Check `op vault list`
in a new T3 session. Git signs with the agent key and SSH uses it for the
`tank` alias. Authorize the public key on that account. Desktop sessions
continue to use 1Password.

### Migrating from Home Manager

1. Before switching each host, provision a fresh system token with
   `sudo opnix token set` using the existing opnix installation. Check for an
   older `/etc/opnix-token` first. The command replaces it.
2. On `gamer`, move the old regular `~/.t3/service.env` aside privately before
   switching so Home Manager can create the link. Preserve any custom settings
   in the template. Keep the existing T3 session running until refresh succeeds.
3. Run `nh os switch` on the matching host and verify the refresh as above.
   Check Atuin, the NAS mount or WSL CLI as applicable. Restart and test T3 on
   `gamer`.
4. After verification, retire the old user bootstrap token and remove obsolete
   copies. Opnix leaves previously managed files in place. Check
   `~/.config/opnix/token`, `~/.config/atuin/key`, `~/.config/personal-share/`,
   `~/.config/1Password/{op-service-account-token,t3-service-account-token}`,
   `~/.ssh/git-signing-agent` and the saved T3 environment. Keep the new link.
   Revoke any shared old token only after all its consumers have migrated.

## 🛠️ Operator Quick Start

These commands require Nix with flakes enabled. This flake supports only
`x86_64-linux`, with the `gamer`, `laptop`, and `work` hosts.

Inspect all supported outputs:

```bash
nix flake show --all-systems
```

Evaluate the flake without building derivations for a lightweight check, or run
the full flake check when builds are appropriate:

```bash
nix flake check --no-build
nix flake check
```

Build the exact system closure for the host being changed, replacing `gamer`
with `laptop` or `work` when appropriate:

```bash
nix build .#nixosConfigurations.gamer.config.system.build.toplevel
```

Build an exported package by name, for example:

```bash
nix build .#flate
```

The complete exported package list is found in `./modules/packages/`.
On configured machines using this repository at `/home/stianrs/nix`, activate
the checkout with:

```bash
nh os switch
```

Unlike the inspection and build commands, activation changes the running
system. It is for machines already configured from this checkout, not for a
fresh installation. See [AGENTS.md](AGENTS.md) for contributor-oriented module,
package, and CI verification guidance.

## 📚 References

Built on the shoulders of those who came before me

- [bjw-s nix-config](https://github.com/bjw-s/nix-config)
- [billimek dotfiles](https://github.com/billimek/dotfiles)
- [Misterio77/nix-starter-config](https://github.com/Misterio77/nix-starter-configs)

## 🧊 Powered by

Built with love, flakes and frustration. ♥

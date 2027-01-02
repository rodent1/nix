![Banner](logo.png)

# ❄️ NixOS and Home Manager

This flake configures three `x86_64-linux` hosts and embeds Home Manager for
`stianrs`. All three use Fish, Starship, and the NixOS opnix service for
1Password secrets.

| Host | Platform | Desktop session | Kubernetes tools | Tailscale |
| --- | --- | --- | --- | --- |
| [gamer](modules/hosts/gamer.nix) | Physical | Pollen (Umbriel) | Yes | Subnet router and exit node |
| [laptop](modules/hosts/laptop.nix) | Physical | Pollen (Umbriel) | Yes | Client |
| [work](modules/hosts/work.nix) | WSL2 | None | No | Disabled |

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
    ├── packages/         # Exported packages, recipes, and generated sources
    └── users/            # Per-user NixOS accounts and Home Manager defaults
```

`import-tree` loads Nix files under `modules/` as flake-parts modules.
Paths with an underscore-prefixed segment, such as `_hardware/` and
`_recipes/`, require explicit imports.

[Host assembly](modules/flake/hosts.nix) combines the default bundles,
[personal defaults](modules/users/stianrs/), and each host bundle into
`nixosConfigurations.<host>`. Each host bundle contains both system and home
configuration. On physical hosts, `modules.desktop.enable` selects the desktop
session and imports the desktop bundle. WSL rejects this option when enabled.
See the [glossary](GLOSSARY.md) for definitions.

NixOS, Home Manager, and the exported packages share the same stable nixpkgs
with local package recipes and `pkgs.unstable`. The Pollen flake builds the
desktop session against its own pinned nixpkgs.

### Pollen desktop session

When changing login managers, use `nh os boot` from the configured checkout
and reboot. Choose **Pollen** at login. The **Umbriel** entry starts the
compositor alone. On laptop, the login screen uses the desktop scale when
only the built-in panel is connected. Enable sharing in Pollen Settings to
use your own appearance and monitor layout at login. A shared layout takes
precedence over the laptop default.

Home Manager writes the base Pollen and Umbriel configuration. Changes made
in Settings take precedence over those files and survive rebuilds. Reset the
affected page in Settings to restore the declarative values.

## 🚀 Bootstrap

Use the output matching your host. A new physical host needs its own host
bundle and generated hardware module.

### Physical hosts: `laptop` or `gamer`

1. Install a minimal NixOS system from the ISO/USB installer and boot into it.
   Ensure the `stianrs` user exists and can use `sudo`.

2. Clone the repository as `stianrs` at the path expected by `programs.nh.flake`.

    ```bash
    nix-shell -p git --run 'git clone https://github.com/rodent1/nix /home/stianrs/nix'
    ```

3. **Check the filesystem UUIDs before switching.** Reformatting can change
   them even on the same host. Compare `lsblk -f` and the installer's
   `/etc/nixos/hardware-configuration.nix` with the matching
   [hardware module](modules/hosts/_hardware/). If the layout or UUIDs
   changed, refresh that module from the new installation and verify the
   entries for `/` and `/boot`.

4. Apply the matching host output. Replace `gamer` with `laptop` as appropriate.

    ```bash
    sudo nixos-rebuild switch \
      --flake /home/stianrs/nix#gamer \
      --option experimental-features "nix-command flakes"
    ```

5. [Provision the system token](#1password-secrets) and enable the SSH agent
   in the 1Password desktop app for SSH and Git signing.
6. Run `sudo tailscale up` and follow the sign-in link.
7. [Install the Kubernetes CLI plugins](modules/home/kubernetes/README.md).

### WSL host: `work`

Install [NixOS-WSL](https://github.com/nix-community/NixOS-WSL) first.
Once `stianrs` can use `sudo`, run these commands as that user inside WSL.

```bash
nix-shell -p git --run 'git clone https://github.com/rodent1/nix /home/stianrs/nix'

sudo nixos-rebuild switch \
  --flake /home/stianrs/nix#work \
  --option experimental-features "nix-command flakes"
```

[Provision the system token](#1password-secrets) for Atuin. For interactive
use, install 1Password and 1Password CLI on Windows and make sure `op.exe`
is on the Windows PATH. Enable Windows Hello in 1Password and select
**Settings > Developer > Integrate with 1Password CLI**. In a new Fish shell,
run `op vault list` and approve the Windows prompt. Fish aliases `op` to
`op.exe`, which WSL finds through the imported Windows PATH.

For SSH and Git signing, [enable the 1Password SSH agent on Windows](https://developer.1password.com/docs/ssh/integrations/wsl/).
In Fish, verify that `ssh-add.exe -l` lists the signing key and
`command -v op-ssh-sign-wsl.exe` finds the signer. Fish and Git use
`ssh.exe`, which reads `%USERPROFILE%\.ssh\config` on Windows.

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

## 🛠️ Development and rebuilds

Run `lefthook install` once per clone to enable the pre-commit hook. It runs
`nix fmt` on staged files and stages the results. See [AGENTS.md](AGENTS.md)
for module conventions and CI checks.

Run these commands from the repository root with flakes enabled. Substitute
the target host for `gamer` when building.

| Task | Command |
| --- | --- |
| Inspect outputs | `nix flake show --all-systems` |
| Evaluate without building | `nix flake check --no-build` |
| Run all checks | `nix flake check` |
| Build a host | `nix build .#nixosConfigurations.gamer.config.system.build.toplevel` |
| Build the exported package | `nix build .#flate` |

On an already configured host, `nh os switch` activates the configuration
from `/home/stianrs/nix` on the running system. Check that checkout before
switching, especially when working in another worktree.

## 📚 References

Built on the shoulders of those who came before me

- [bjw-s nix-config](https://github.com/bjw-s/nix-config)
- [billimek dotfiles](https://github.com/billimek/dotfiles)
- [Misterio77/nix-starter-configs](https://github.com/Misterio77/nix-starter-configs)

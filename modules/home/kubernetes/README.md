# Kubernetes CLI plugins

Home Manager installs `kubectl` and [Krew](https://krew.sigs.k8s.io/) on
`laptop` and `gamer`. The `work` host disables Kubernetes tooling.
Install and update plugins separately for each user on each host.

## First-time setup

After activation, install Krew as a `kubectl` plugin.

```sh
krew install krew
```

Open a new Fish shell so it adds the newly created `~/.krew/bin` to `PATH`.
Then install the recommended plugins and verify the result.

```sh
kubectl krew install \
  browse-pvc \
  cnpg \
  kopiur \
  node-shell \
  rook-ceph \
  view-secret
kubectl krew list
```

### Recommended plugins

| Plugin | Purpose |
|---|---|
| `browse-pvc` | Browse Kubernetes persistent volume claims |
| `cnpg` | Manage CloudNativePG PostgreSQL clusters |
| `kopiur` | Operate the kopiur backup operator |
| `node-shell` | Open a shell on Kubernetes nodes |
| `rook-ceph` | Inspect and manage Rook-Ceph storage |
| `view-secret` | Decode and inspect Kubernetes secrets |

## Updates

`kubectl krew update` refreshes the plugin index. `kubectl krew upgrade`
upgrades all installed plugins, including Krew itself. To upgrade a single
plugin, name it explicitly, for example `kubectl krew upgrade cnpg`.

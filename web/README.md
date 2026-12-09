# my-project

TODO: add a short description of `my-project`.

## Development

### 0. Windows prerequisites (skip on Linux/macOS)
Use **WSL2** and keep the repository inside the WSL2 filesystem (e.g., `~/projects/my-project`) rather than `/mnt/c/`. Enable the WSL2 backend in Docker Desktop.

### 1. Container runtime
Install **Docker** (rootful or rootless) or **Podman** (rootful or rootless) and make sure its socket is running.

> [!NOTE]
> On Linux with **rootless** Docker or Podman, the host must delegate the cgroup v2 `cpuset` controller to user sessions so `k3s`/`kubelet` can start (systemd: `Delegate=cpu cpuset io memory pids` on `user@.service`; non-systemd: `pam_cgfs`/`elogind` or `+cpuset` in parent `cgroup.subtree_control`).

### 2. Install Nix and enable flakes
Install Nix from the [Nix download page](https://nixos.org/download.html) and add the following to `~/.config/nix/nix.conf` (or `/etc/nix/nix.conf`):

```ini
experimental-features = nix-command flakes
```

### 3. Enter the development shell
All Kubernetes and project tools are provided declaratively by `flake.nix`:

```bash
nix develop
```

> [!TIP]
> Install [direnv](https://direnv.net/) and run `direnv allow` once to enter the Nix dev shell automatically whenever you `cd` into this directory.

### 4. Run `just`
Run `just` to list every available command for this repository:

```bash
just
```

To boot the local Kubernetes cluster (`k3d`) and live-reloading `Tilt` dev loop:

```bash
just start
```

## Architecture

- **`apps/my-service/`** — Standalone, non-root, 12-Factor OCI container exposing `/healthz`. Add sibling folders under `apps/` as services grow.
- **`deploy/k8s/`** — Pure Kustomize manifests (`base/`, `components/`, `overlays/{dev,prod}`, plus `k3d.yaml`).
- **`deploy/compose/`** — Explicit Docker/Podman hosting entrypoint (`compose.yaml`, `.env.example`) sharing the same images and env contract.

## Production Deployment

- **Kubernetes:** render or apply `deploy/k8s/overlays/prod` (`kustomize build deploy/k8s/overlays/prod` / `kubectl apply -k deploy/k8s/overlays/prod`).
- **Docker / Podman Compose:**
  ```bash
  cd deploy/compose
  cp .env.example .env
  docker compose up -d --build   # or: podman compose up -d --build
  ```

## Customizing this template

Find every remaining placeholder (including hidden files) with zero false positives:

```bash
rg -i --hidden -g '!.git' 'my[-_](project|service)|example\.com|TODO'
```

| Placeholder | Replace with |
| :--- | :--- |
| `my-project` | Project name (namespace, `k3d` cluster `my-project-dev`, dev host `my-project.localhost`) |
| `my-service` / `MY_SERVICE` | First service name (`apps/my-service/`, `deploy/k8s/base/my-service/`, `MY_SERVICE_*` env vars) |
| `example.com` | Production domain (`my-project.example.com`) |
| `TODO` | Project description, placeholder container, and cluster-specific annotations |

Remove this section once every match is replaced.

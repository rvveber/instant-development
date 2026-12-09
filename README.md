# instant-development

Templates that instantly kickstart easy-to-use encapsulated application development for most kinds of software projects.

## Available Templates

| Template | Scope | Included |
| :--- | :--- | :--- |
| `base` *(default)* | Libraries, CLIs, and non-web projects | `flake.nix`, `.envrc`, `justfile`, `.gitignore`, `README.md` |
| `web` | Web applications and deployable services | Everything in `base`, plus `apps/my-service/` (standalone non-root OCI image), `deploy/k8s/` (Kustomize `base`/`components`/`overlays/{dev,prod}` + `k3d.yaml`), `deploy/compose/` (`compose.yaml` + `.env.example`), and `Tiltfile` (direct `k3d` import + `live_update`) |

## Usage

Initialize an empty directory directly from GitHub:

```bash
# Non-web / general project
nix flake init -t github:rvveber/instant-development#base

# Web / service project (Kubernetes + Compose)
nix flake init -t github:rvveber/instant-development#web
```

### Pinning via NixOS Flake Registry (optional)

Register this repo in your NixOS flake so templates are always available read-only from `/nix/store` without network access:

```nix
# In your NixOS flake inputs:
inputs.instant-development.url = "github:rvveber/instant-development";

# In your NixOS configuration:
nix.registry.instant.flake = inputs.instant-development;
```

Then initialize new projects with:

```bash
nix flake init -t instant#base
nix flake init -t instant#web
```

## Versioning

Each initialized template stamps its source and git tag on line 1 of `flake.nix` (e.g., `# template: github:rvveber/instant-development#web@v1.0.0`), making it easy to audit projects (`rg '^# template:'`) and inspect changes between template releases with `git diff <old-tag>..main`.

## Placeholder Convention

Every replaceable identifier in these templates uses explicit, syntax-valid tokens so `just verify` and `just start` work immediately out of the box **and** every placeholder can be located with a single grep:

```bash
rg -i --hidden -g '!.git' 'my[-_](project|service)|example\.com|TODO'
```

| Placeholder | Meaning |
| :--- | :--- |
| `my-project` | Project name (Kubernetes namespace, `k3d` cluster `my-project-dev`, local host `my-project.localhost`) |
| `my-service` / `MY_SERVICE` | First service name (`apps/my-service/`, K8s/Compose service, `MY_SERVICE_*` env vars) |
| `example.com` | Production domain (`my-project.example.com`) |
| `TODO` | Unconfigured recipes, descriptions, or cluster-specific annotations |

## Host Prerequisites (`web`)

The `web` template auto-detects and supports all four container runtime modes without requiring `podman-docker` or manual `DOCKER_SOCK` exports:

| Runtime | Socket | Host prerequisites |
| :--- | :--- | :--- |
| **Docker (rootful)** | `/var/run/docker.sock` | Docker daemon running; user in `docker` group |
| **Docker (rootless)** | `$XDG_RUNTIME_DIR/docker.sock` | Rootless Docker running (`docker.service` user unit) + cgroup v2 `cpuset` delegation |
| **Podman (rootful)** | `/run/podman/podman.sock` | `systemctl enable --now podman.socket`; socket accessible to user (group/ACL) |
| **Podman (rootless)** | `$XDG_RUNTIME_DIR/podman/podman.sock` | `systemctl --user enable --now podman.socket` + cgroup v2 `cpuset` delegation |

For **rootless** Docker or Podman on Linux, systemd must delegate cgroup v2 `cpuset` to user sessions so `k3s`/`kubelet` can start:

```nix
# NixOS:
systemd.services."user@".serviceConfig.Delegate = "cpu cpuset io memory pids";
```

*(On non-NixOS systemd distros, set `Delegate=cpu cpuset io memory pids` under `[Service]` in `/etc/systemd/system/user@.service.d/delegate.conf`, reload systemd, and re-login. On non-systemd Linux such as OpenRC/runit, delegate `cpuset` via your cgroup manager like `pam_cgfs`/`elogind` or enable `+cpuset` in the parent `cgroup.subtree_control`.)*

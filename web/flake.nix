# template: github:rvveber/instant-development#web@v1.0.0
{
  description = "my-project — TODO: add a short project description";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs supportedSystems (system:
          f (import nixpkgs { inherit system; })
        );
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            just
            jq
            kubectl
            kustomize
            k3d
            tilt
            kubeconform
            docker-compose
          ];

          shellHook = ''
            export KUBECONFIG="$PWD/.kube/config"

            # Resolve container runtime socket across Docker (rootful/rootless) and Podman (rootful/rootless).
            if [ -z "''${DOCKER_HOST:-}" ]; then
              # 1. Respect an active Docker CLI context (e.g., Docker rootless, Desktop, Colima, OrbStack).
              if command -v docker >/dev/null 2>&1; then
                _ctx_host="$(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null || true)"
                if [ -n "$_ctx_host" ] && [ "''${_ctx_host#unix://}" != "$_ctx_host" ] && [ -S "''${_ctx_host#unix://}" ]; then
                  export DOCKER_HOST="$_ctx_host"
                fi
                unset _ctx_host
              fi

              # 2. Otherwise probe standard rootful and rootless sockets.
              if [ -z "''${DOCKER_HOST:-}" ]; then
                _runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
                for _sock in \
                  /var/run/docker.sock \
                  "$_runtime_dir/docker.sock" \
                  "$_runtime_dir/podman/podman.sock" \
                  /run/podman/podman.sock
                do
                  if [ -S "$_sock" ] && [ -w "$_sock" ]; then
                    export DOCKER_HOST="unix://$_sock"
                    break
                  fi
                done
                unset _runtime_dir _sock
              fi
              # 3. Fallback for macOS / VM-based Podman Machine socket.
              if [ -z "''${DOCKER_HOST:-}" ] && command -v podman >/dev/null 2>&1; then
                _pm_sock="$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}' 2>/dev/null || true)"
                if [ -n "$_pm_sock" ] && [ -S "$_pm_sock" ]; then
                  export DOCKER_HOST="unix://$_pm_sock"
                fi
                unset _pm_sock
              fi
            fi

            # k3d reads DOCKER_SOCK separately from DOCKER_HOST for bind-mounting into helper containers.
            if [ -z "''${DOCKER_SOCK:-}" ] && [ -n "''${DOCKER_HOST:-}" ] && [ "''${DOCKER_HOST#unix://}" != "$DOCKER_HOST" ]; then
              export DOCKER_SOCK="''${DOCKER_HOST#unix://}"
            fi

            # Pick a CLI guaranteed to target the exact same daemon as k3d (works with or without podman-docker).
            if [ -z "''${CONTAINER_CLI:-}" ]; then
              _real_sock="$(readlink -f "''${DOCKER_SOCK:-}" 2>/dev/null || printf '%s' "''${DOCKER_SOCK:-}")"
              if [[ "$_real_sock" == *podman* ]] && command -v podman >/dev/null 2>&1; then
                export CONTAINER_HOST="''${CONTAINER_HOST:-$DOCKER_HOST}"
                export CONTAINER_CLI="podman --remote"
              elif command -v docker >/dev/null 2>&1; then
                export CONTAINER_CLI="docker"
              elif command -v podman >/dev/null 2>&1; then
                export CONTAINER_CLI="podman --remote"
              fi
              unset _real_sock
            fi
          '';
        };
      });
    };
}

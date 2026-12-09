{
  description = "Project templates for encapsulated Nix development environments";

  outputs = { self }: {
    templates = {
      default = self.templates.base;

      base = {
        path = ./base;
        description = "Minimal Nix flake + direnv + justfile project boilerplate";
        welcomeText = ''
          # Initialized the `base` template

          Find every placeholder to customize:

          ```bash
          rg -i --hidden -g '!.git' 'my-project|TODO'
          ```

          Next steps:
          1. Replace `my-project` and complete the `TODO` markers in `flake.nix`, `justfile`, and `README.md`.
          2. Run `direnv allow` (or `nix develop`).
          3. Run `just` to list available commands.
        '';
      };

      web = {
        path = ./web;
        description = "Web/service boilerplate with Kubernetes-native dev (Nix + k3d + Tilt + Kustomize + Compose)";
        welcomeText = ''
          # Initialized the `web` template

          Find every placeholder to customize (zero false positives):

          ```bash
          rg -i --hidden -g '!.git' 'my[-_](project|service)|example\.com|TODO'
          ```

          Placeholders:
          - `my-project` — project name (namespace, k3d cluster, dev host `my-project.localhost`)
          - `my-service` / `MY_SERVICE` — first service (`apps/my-service/`, `MY_SERVICE_*` env vars)
          - `example.com` — production domain (`my-project.example.com`)

          Next steps:
          1. Rename `apps/my-service` and `deploy/k8s/base/my-service`, then replace the placeholders above.
          2. Run `direnv allow` (or `nix develop`).
          3. Run `just check`, then `just start`.
        '';
      };
    };
  };
}

# Optional Kustomize Components

Place optional, reusable backing services (such as databases, object storage, or message queues) here as Kustomize Components (`apiVersion: kustomize.config.k8s.io/v1alpha1`, `kind: Component`).

Enable components per environment in `deploy/k8s/overlays/<env>/kustomization.yaml`:

```yaml
components:
  - ../../components/postgres
```

This lets `overlays/dev` bundle self-contained stateful dependencies locally while allowing `overlays/prod` to either include them or wire external/operator-managed services via `ConfigMap` and `Secret`.

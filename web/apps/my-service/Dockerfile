# TODO: replace this placeholder image with your service's real build/runtime.
# Keep non-root execution, an HTTP /healthz endpoint, and writable ownership on
# any directory targeted by Tilt `live_update` (prod enforces readOnlyRootFilesystem).

FROM nginxinc/nginx-unprivileged:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --chown=101:101 public/ /srv/www/

EXPOSE 8080

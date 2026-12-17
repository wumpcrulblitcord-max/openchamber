# Render deployment wrapper around the official OpenChamber release image.
# The official image includes OpenChamber + OpenCode and its own entrypoint.
FROM ghcr.io/openchamber/openchamber:latest

USER root

# The wrapper needs `su` to prepare the Render disk as root, then run
# OpenChamber as the image's non-root `openchamber` user (UID/GID 1000).
RUN apt-get update \
    && apt-get install -y --no-install-recommends util-linux \
    && rm -rf /var/lib/apt/lists/*

COPY --chmod=755 render-entrypoint.sh /usr/local/bin/render-entrypoint.sh

# Render's default web-service port. OPENCHAMBER_PORT is set in render.yaml.
EXPOSE 10000

ENTRYPOINT ["sh", "/usr/local/bin/render-entrypoint.sh"]

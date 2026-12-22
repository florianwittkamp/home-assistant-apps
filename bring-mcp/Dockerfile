FROM ghcr.io/home-assistant/base:3.24

WORKDIR /app
COPY package*.json tunnel.sha256 ./
RUN apk add --no-cache 'nodejs~24' \
    && apk add --no-cache --virtual .build-deps npm unzip \
    && npm ci --omit=dev --ignore-scripts \
    && npm cache clean --force \
    && apk_arch="$(apk --print-arch)" \
    && case "$apk_arch" in x86_64) arch=amd64 ;; aarch64) arch=arm64 ;; *) exit 1 ;; esac \
    && archive="tunnel-client-v0.0.23-linux-$arch.zip" \
    && curl -fsSLO "https://github.com/openai/tunnel-client/releases/download/v0.0.23/$archive" \
    && test "$(sha256sum "$archive")" = "$(awk -v file="$archive" '$2 == file' tunnel.sha256)" \
    && unzip -q "$archive" -d /opt/tunnel \
    && chmod +x /opt/tunnel/tunnel-client \
    && rm "$archive" \
    && apk del .build-deps \
    && /opt/tunnel/tunnel-client init --help >/dev/null \
    && node --version

ENV PATH="/opt/tunnel:/app/node_modules/.bin:${PATH}"
COPY run.sh *.mjs ./
# Preserve the Home Assistant base image's /init entrypoint.
CMD ["/command/with-contenv", "/bin/sh", "/app/run.sh"]

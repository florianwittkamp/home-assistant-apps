FROM node:25-bookworm-slim
WORKDIR /app
COPY tunnel.sha256 .
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip jq \
    && rm -rf /var/lib/apt/lists/* \
    && archive="tunnel-client-v0.0.23-linux-$(dpkg --print-architecture).zip" \
    && curl -fsSLO "https://github.com/openai/tunnel-client/releases/download/v0.0.23/$archive" \
    && sha256sum --check --ignore-missing tunnel.sha256 \
    && unzip -q "$archive" -d /opt/tunnel && chmod +x /opt/tunnel/tunnel-client \
    && /opt/tunnel/tunnel-client init --help >/dev/null && rm "$archive"
ENV PATH="/opt/tunnel:/app/node_modules/.bin:${PATH}"
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force
COPY run.sh .
ENTRYPOINT ["/bin/sh", "/app/run.sh"]

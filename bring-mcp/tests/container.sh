#!/usr/bin/env bash
set -euo pipefail
options=$(mktemp)
trap 'docker rm -f bring-startup >/dev/null 2>&1 || true; rm -f "$options"' EXIT
echo '{"bring_email":"test@example.org","bring_password":"fake","openai_api_key":"fake","openai_tunnel_id":"tunnel_0123456789abcdef0123456789abcdef"}' > "$options"
docker run -d --name bring-startup --network none -v "$options:/data/options.json:ro" bring-ci
for attempt in {1..20}; do
  if docker logs bring-startup 2>&1 | grep -F 'is running on STDIO'; then
    docker stop -t 10 bring-startup
    test "$(docker inspect -f '{{.State.ExitCode}}' bring-startup)" != 137
    exit 0
  fi
  test "$(docker inspect -f '{{.State.Running}}' bring-startup)" = true || break
  sleep 1
done
docker logs --tail 20 bring-startup
exit 1

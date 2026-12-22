#!/usr/bin/env bash
# Linux Docker host only. Reach the app from the bridge gateway, without
# publishing a port. Discovery never authenticates to Bring.
set -euo pipefail
options=$(mktemp)
container=
cleanup() {
  if [[ -n "$container" ]]; then docker rm -f "$container" >/dev/null; fi
  rm -f "$options"
}
trap cleanup EXIT
echo '{"bring_email":"test@example.org","bring_password":"fake","assist_enabled":true,"tunnel_enabled":false}' > "$options"
container=$(docker run -d --network bridge -v "$options:/data/options.json:ro" bring-ci)
ip=$(docker inspect -f '{{.NetworkSettings.Networks.bridge.IPAddress}}' "$container")
test -n "$ip"
for attempt in {1..20}; do
  if curl --noproxy '*' -fs --max-time 3 "http://$ip:8080/mcp" \
      -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
      -H 'MCP-Protocol-Version: 2025-11-25' \
      -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' |
      jq -e '(.result.tools | map(.name) | unique | length) == 19'; then
    docker stop -t 10 "$container"
    test "$(docker inspect -f '{{.State.ExitCode}}' "$container")" != 137
    exit 0
  fi
  test "$(docker inspect -f '{{.State.Running}}' "$container")" = true || break
  sleep 1
done
docker logs --tail 20 "$container"
exit 1

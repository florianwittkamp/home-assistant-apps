#!/usr/bin/env bash
# Linux Docker host only. Reach the app from the bridge gateway, without
# publishing a port. Discovery never authenticates to Bring.
set -euo pipefail
options=$(mktemp)
container=
fixture=$(mktemp -d)
python3 tests/mock-supervisor.py "$fixture" &
mock=$!
cleanup() {
  if [[ -n "$container" ]]; then docker rm -f "$container" >/dev/null; fi
  kill "$mock" 2>/dev/null || true
  rm -f "$options" "$fixture/supervisor.sock" "$fixture/registered"
  rmdir "$fixture"
}
trap cleanup EXIT
echo '{"bring_email":"test@example.org","bring_password":"fake","assist_enabled":true,"tunnel_enabled":false}' > "$options"
if [[ ${1:-} == both ]]; then
  echo '{"bring_email":"test@example.org","bring_password":"fake","assist_enabled":true,"tunnel_enabled":true,"openai_api_key":"fake","openai_tunnel_id":"tunnel_0123456789abcdef0123456789abcdef"}' > "$options"
fi
# Block external name resolution while testing the real tunnel binary.
container=$(docker run -d --hostname test-bring-mcp \
  -v "$fixture:/tmp/test-supervisor:ro" -e SUPERVISOR_SOCKET=/tmp/test-supervisor/supervisor.sock \
  --network bridge --dns 127.0.0.1 -v "$options:/data/options.json:ro" bring-ci)
ip=$(docker inspect -f '{{.NetworkSettings.Networks.bridge.IPAddress}}' "$container")
test -n "$ip"
for attempt in {1..20}; do
  if [[ ${1:-} == both ]]; then
    # Require the tunnel's IPv4 loopback listener before testing Assist.
    if ! docker exec "$container" awk '$2 == "0100007F:1F90" && $4 == "0A" {ok=1} END {exit !ok}' /proc/net/tcp; then
      test "$(docker inspect -f '{{.State.Running}}' "$container")" = true || break
      sleep 1
      continue
    fi
  fi
  if [[ ! -f "$fixture/registered" ]]; then
    sleep 1
    continue
  fi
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

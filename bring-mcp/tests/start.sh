#!/bin/sh
set -eu
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
export TMPDIR="$d" OPTIONS_FILE="$d/options.json" PATH="$d:$PATH"
cat > "$d/tunnel-client" <<'MOCK'
#!/bin/sh
set -eu
case "$1" in
    init) test "$3" != "" && touch "$3/initialized" ;;
    run) test -f "$3/initialized" && test "$BRING_EMAIL" = test@example.org &&
         test "$BRING_PASSWORD" = 'a b&c' && test "$CONTROL_PLANE_API_KEY" = fake ;;
    *) exit 1 ;;
esac
MOCK
chmod +x "$d/tunnel-client"
echo '{}' > "$OPTIONS_FILE"
if sh run.sh 2>"$d/error"; then exit 1; fi
grep -q bring_email "$d/error"
echo '{"bring_email":"test@example.org","bring_password":"a b&c","openai_api_key":"fake","openai_tunnel_id":"tunnel_0123456789abcdef0123456789abcdef"}' > "$OPTIONS_FILE"
sh run.sh
node tests/discovery.mjs

# Intercept the Linux entrypoint on non-HA hosts.
cat > "$d/node" <<'MOCK'
#!/bin/sh
set -eu
test "$1" = assist.mjs
if [ "$EXPECT" = both ]; then
    test -f "$2/initialized"
    test "$CONTROL_PLANE_API_KEY" = fake
else
    test "$#" = 1
    test -z "${CONTROL_PLANE_API_KEY:-}"
fi
MOCK
chmod +x "$d/node"
options=$(cat "$OPTIONS_FILE")
echo "$options" | jq '.assist_enabled=true | .tunnel_enabled=true' > "$OPTIONS_FILE"
EXPECT=both sh run.sh
echo "$options" | jq 'del(.openai_api_key,.openai_tunnel_id) | .assist_enabled=true | .tunnel_enabled=false' > "$OPTIONS_FILE"
EXPECT=assist sh run.sh
for flags in '{"assist_enabled":false,"tunnel_enabled":false}' '{"assist_enabled":true}' '{"assist_enabled":"false"}'; do
    echo "$options" | jq --argjson flags "$flags" 'del(.openai_api_key) + $flags' > "$OPTIONS_FILE"
    if sh run.sh 2>"$d/error"; then exit 1; fi
done

# Home Assistant sends empty strings for the visible, unused tunnel options.
echo "$options" | jq '.assist_enabled=true | .tunnel_enabled=false | .openai_api_key="" | .openai_tunnel_id=""' > "$OPTIONS_FILE"
EXPECT=assist sh run.sh
for field in openai_api_key openai_tunnel_id; do
    echo "$options" | jq --arg key "$field" '.tunnel_enabled=true | .[$key]=""' > "$OPTIONS_FILE"
    if sh run.sh 2>"$d/error"; then exit 1; fi
    grep -q "$field" "$d/error"
done

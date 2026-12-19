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

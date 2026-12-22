#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")"
read_option() {
    jq -er --arg key "$1" '.[$key] | strings | select(length > 0)' "${OPTIONS_FILE:-/data/options.json}" 2>/dev/null || {
        echo "Missing or invalid app option: $1" >&2
        exit 1
    }
}
BRING_EMAIL=$(read_option bring_email)
BRING_PASSWORD=$(read_option bring_password)
flag() {
    jq -r --arg key "$1" --argjson fallback "$2" '
        if has($key) then .[$key] else $fallback end |
        if type == "boolean" then . else error("Invalid switch: " + $key) end
    ' "${OPTIONS_FILE:-/data/options.json}"
}
assist=$(flag assist_enabled false)
tunnel=$(flag tunnel_enabled true)
if [ "$tunnel" = false ]; then
    if [ "$assist" = false ]; then
        echo "Enable Assist or the OpenAI tunnel." >&2
        exit 1
    fi
    export BRING_EMAIL BRING_PASSWORD
    exec node assist.mjs
fi

CONTROL_PLANE_API_KEY=$(read_option openai_api_key)
id=$(read_option openai_tunnel_id)
profile_dir=$(mktemp -d)
command="env -u CONTROL_PLANE_API_KEY bring-mcp"
if [ "$assist" = true ]; then
    command="env -u CONTROL_PLANE_API_KEY node /app/relay.mjs"
fi
tunnel-client init --profile-dir "$profile_dir" --profile bring --sample sample_mcp_stdio_local \
    --tunnel-id "$id" --mcp-command "$command"
export BRING_EMAIL BRING_PASSWORD CONTROL_PLANE_API_KEY
if [ "$assist" = true ]; then
    exec node assist.mjs "$profile_dir"
fi
exec tunnel-client run --profile-dir "$profile_dir" --profile bring

#!/bin/sh
set -eu
umask 077
read_option() {
    jq -er --arg key "$1" '.[$key] | strings | select(length > 0)' "${OPTIONS_FILE:-/data/options.json}" 2>/dev/null || {
        echo "Missing or invalid app option: $1" >&2
        exit 1
    }
}
BRING_EMAIL=$(read_option bring_email)
BRING_PASSWORD=$(read_option bring_password)
CONTROL_PLANE_API_KEY=$(read_option openai_api_key)
id=$(read_option openai_tunnel_id)
profile_dir=$(mktemp -d)
tunnel-client init --profile-dir "$profile_dir" --profile bring --sample sample_mcp_stdio_local \
    --tunnel-id "$id" --mcp-command "env -u CONTROL_PLANE_API_KEY bring-mcp"
export BRING_EMAIL BRING_PASSWORD CONTROL_PLANE_API_KEY
exec tunnel-client run --profile-dir "$profile_dir" --profile bring

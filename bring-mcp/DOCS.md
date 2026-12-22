# Bring MCP

## Configuration

Enter your Bring! account email (`bring_email`) and password (`bring_password`). Choose at least one connection, save and restart. The default is tunnel only. Existing tunnel installations keep their credentials and need no changes. For Assist alone, enable Assist and disable the tunnel.

| Mode | `assist_enabled` | `tunnel_enabled` | OpenAI tunnel credentials |
| --- | --- | --- | --- |
| Assist only | true | false | Optional, can be removed |
| Tunnel only (default) | false | true | Required |
| Both | true | true | Required |

### Assist

1. Enable Assist and start the app.
2. Under **Settings → Devices & services → Discovered**, confirm the [Model Context Protocol Client](https://www.home-assistant.io/integrations/mcp/) suggestion. If the same URL is already configured, keep the existing entry.
3. In the settings of your AI conversation agent, select **Bring! Shopping Lists** under **AI tools** and save. Use that agent for Assist. Ask it to list your shopping lists.

If no suggestion appears and the app is not already configured, select **Add integration → Model Context Protocol Client**. Enter `http://<app-hostname>:8080/mcp` using the hostname on the app information page. Turning Assist off and restarting withdraws the announcement. Manage existing client entries separately in Home Assistant.

The endpoint has no separate login. It accepts requests from the container’s IPv4 default gateway (the host on Home Assistant OS). Other host-network processes can also access it. Only enable it on a trusted host. Do not publish or proxy this port. Tools can modify shared lists.

### OpenAI Secure Tunnel

Leave the optional tunnel ID and API key blank for Assist only. To use the tunnel, fill in both fields before restarting.

Create a tunnel in the [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) and associate the intended workspace. Enter its ID (`openai_tunnel_id`) and runtime key (`openai_api_key`) with permission to read and use that tunnel. Stop any previous client using this ID before starting the app. Select the tunnel in your MCP client and ask for the names of your lists.

## Moving from the beta

Stable and Beta have separate settings and internal hostnames. Enable Assist in Stable and use its hostname for the MCP Client connection. If the client still points to Beta, remove that integration entry and add the Stable endpoint. Select **Bring! Shopping Lists** again in the conversation agent. Verify a read request before stopping Beta. Only one app should run a given tunnel ID at a time.

## Development

For local development, use the Node.js LTS line specified in the Dockerfile, npm, jq and Bash. Run these commands from the app directory.

```sh
npm ci --ignore-scripts
npm test
npm run build
docker build -t bring-ci .
bash tests/container.sh
```

The npm build checks the shell entrypoint and installed binary. Docker builds the actual image. Tests use synthetic credentials.

For tunnel updates, run `bash scripts/tunnel-update.sh` from the repository root with GitHub CLI authenticated. Review the release notes and proposed diff. On a clean branch, add `--apply` to update the Dockerfile and checksum file. Inspect the changes before committing. Verify both CI builds, startup, reconnection and read-only discovery before starting the release workflow.

The app uses the [official Home Assistant Alpine base](https://contributors.home-assistant.io/apps/guides/dockerfile/) and its S6 entrypoint. Leave Docker init disabled in config.yaml so that /init runs as PID 1. S6 runs the tunnel directly in tunnel-only mode. With Assist enabled, Node serves stateless Streamable HTTP and optionally starts the tunnel with a private Unix socket relay. Both paths share one BringClient and its per-list write queue. If the tunnel process exits in combined mode, the app exits too. The Supervisor watchdog can restart the container if the command exits. The offline startup test uses a mock options file and stops the container after the MCP server starts.

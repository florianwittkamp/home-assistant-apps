# Bring MCP

## Configuration

Create a tunnel in the [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) and associate the intended workspace. In the app configuration, enter these options.

| Option | Value |
| --- | --- |
| `bring_email` | Bring! account email |
| `bring_password` | Bring! account password |
| `openai_tunnel_id` | Tunnel ID from the Platform |
| `openai_api_key` | Runtime API key authorized for the tunnel |

Save and start the app. Select the tunnel in your MCP client and check that the Bring! tools appear. Ask for the names of your lists to verify Bring authentication, which happens on first use. Avoid write tests on shared lists.

When moving an existing tunnel, stop the old client before starting this app with its ID. To roll back, stop the app before restarting the old client.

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

The app uses the [official Home Assistant Alpine base](https://contributors.home-assistant.io/apps/guides/dockerfile/) and its S6 entrypoint. Leave Docker init disabled in config.yaml so that /init runs as PID 1. S6 runs the single foreground tunnel command. The Supervisor watchdog can restart the container if the command exits. The offline startup test uses a mock options file and stops the container after the MCP server starts.

# Bring MCP 0.1.0

Private prototype for Home Assistant OS. Local build only. Linux arm64 and amd64 are targets pending hardware validation.

1. Create a separate test tunnel in the [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) and associate the desired workspace.
2. Enter Bring email, Bring password, tunnel ID and runtime API key in the app options. Protect backups containing options.
3. Start manually. Verify discovery and a read-only list query before switching any existing connection. Keep the old client stopped when using its tunnel ID. To roll back, stop the app before restarting the old client.

No inbound ports required. The app starts the published bring-mcp package via STDIO. Authentication to Bring happens on demand.

## Development

Use Node 24+, npm, jq and a POSIX shell. Run npm ci, npm test and npm run build in this directory. Tests use synthetic credentials and request tool discovery only. Build the actual image separately with Docker.

Update dependencies manually. Pin bring-mcp with npm install --save-exact and review the lockfile. For tunnel updates, update Dockerfile and both hashes in tunnel.sha256 from the official OpenAI release. Verify both images, startup, reconnection and read-only discovery before bumping config.yaml.

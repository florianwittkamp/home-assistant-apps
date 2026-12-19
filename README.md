# Home Assistant Apps

Private development repository. The first app runs the published Bring MCP package behind an outbound OpenAI Secure MCP Tunnel. No public image or release yet.

For local testing on Home Assistant OS, copy the contents of bring-mcp (excluding node_modules) to /addons/bring-mcp and refresh the app store. Keep credentials in the app options only. See [setup](bring-mcp/DOCS.md).

## Private CI and updates

Pushes to main, pull requests and manual runs build the image on native AMD64 and ARM64 GitHub runners. Tests run without network access using synthetic credentials. Images stay on the temporary runners. No deployment or publication is configured.

Dependabot checks npm, the Docker base image and GitHub Actions weekly. Review and merge updates manually. The tunnel binary and its checksums still require a manual update as described in the app docs.

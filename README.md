# Home Assistant Apps

A collection of apps for Home Assistant OS. The first app connects a Bring! shopping account to MCP clients through the OpenAI Secure MCP Tunnel.

| App | Version | Architectures | Status |
| --- | --- | --- | --- |
| [Bring MCP](bring-mcp/DOCS.md) | 0.1.0 | aarch64, amd64 | Prototype, local installation |

Both Linux images have passed container tests on GitHub runners. Installation on Home Assistant hardware, recovery after network interruptions and a live tunnel session still need verification. No prebuilt image is published.

## Bring MCP

The app runs the [Bring MCP npm package](https://www.npmjs.com/package/bring-mcp) on Node.js 24 LTS. It provides 19 tools for inspecting lists, managing items and working with item details and images. See the [tool catalog](https://github.com/florianwittkamp/bring-mcp#readme) for individual operations.

    ChatGPT or Codex → OpenAI Secure MCP Tunnel → tunnel-client → STDIO → Bring MCP → Bring! API

The tunnel client initiates the connection from the app. No inbound port or public hostname is required. The app does not expose a local HTTP endpoint for Home Assistant Assist.

## Try it on Home Assistant OS

You need a Bring! account, a workspace with access to [OpenAI Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels), and permission to install local apps.

1. Download this repository. Copy the contents of [bring-mcp/](bring-mcp/) into the Home Assistant **addons** share under `/addons/bring-mcp/`. Keep the Dockerfile and config.yaml directly in that directory.
2. Open **Settings → Apps → App store**, refresh the store and install **Bring MCP** under local apps. The first build requires internet access.
3. Follow the [configuration guide](bring-mcp/DOCS.md) to set the four options and test the connection. Startup is manual by default.

Only grant access to trusted users. The tools can change real shopping lists. Treat app options and backups as sensitive. Never include credentials, shopping data or raw logs in issues.

## Maintenance

| Component | Update process |
| --- | --- |
| npm dependencies, Docker base image, GitHub Actions | Dependabot checks weekly. Review Node major upgrades separately against the LTS schedule. |
| OpenAI tunnel client | [Daily check](.github/workflows/tunnel.yml) compares the pinned version and upstream checksums. For a newer release it verifies both Linux archives and opens an issue with a proposed patch. |
| Container builds | [CI](.github/workflows/ci.yml) builds on native AMD64 and ARM64 runners for pull requests, pushes to main and manual runs. Offline tests check startup, tool discovery and tunnel profile creation. |

Updates require review. Workflows do not publish images, merge changes or deploy to Home Assistant. See the [development notes](bring-mcp/DOCS.md#development) for local tests and updates.

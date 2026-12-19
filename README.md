# Home Assistant Apps

[![Bring MCP CI](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml)
[![App version 0.1.0](https://img.shields.io/badge/Bring_MCP-0.1.0-blue)](bring-mcp/config.yaml)
[![Supported architectures aarch64 and amd64](https://img.shields.io/badge/arch-aarch64%20%7C%20amd64-087e8b)](bring-mcp/config.yaml)

A collection of apps for Home Assistant OS. The first app connects a Bring! shopping account to MCP clients through the OpenAI Secure MCP Tunnel.

| App | Version | Architectures | Status |
| --- | --- | --- | --- |
| [Bring MCP](bring-mcp/README.md) | 0.1.0 | aarch64, amd64 | Prototype |

Both Linux images have passed container tests on GitHub runners. Installation on Home Assistant hardware, recovery after network interruptions and a live tunnel session still need verification. No prebuilt image is published.

## Bring MCP

The app runs the [Bring MCP npm package](https://www.npmjs.com/package/bring-mcp) on Node.js 24 LTS. It provides 19 tools for inspecting lists, managing items and working with item details and images. See the [tool catalog](https://github.com/florianwittkamp/bring-mcp#readme) for individual operations.

    ChatGPT or Codex → OpenAI Secure MCP Tunnel → tunnel-client → STDIO → Bring MCP → Bring! API

The tunnel client initiates the connection from the app. No inbound port or public hostname is required. The app does not expose a local HTTP endpoint for Home Assistant Assist.

## Install on Home Assistant OS

The Supervisor must be able to clone the repository. While this GitHub repository is private, the standard link below will not work with anonymous access. Signing in to GitHub in your browser does not sign in the Supervisor. Do not put access tokens in repository URLs.

[![Add this app repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fflorianwittkamp%2Fhome-assistant-apps)

1. Use the button above and confirm **Add**. Alternatively, open **Settings → Apps → Install app → ⋮ → Repositories** and add the repository URL below.
2. Find **Bring MCP** under **Florian Wittkamp Home Assistant Apps** and choose **Install**. Home Assistant builds the image on your device, which requires internet access.
3. Follow the [configuration guide](bring-mcp/DOCS.md) to connect your Bring! account and OpenAI tunnel. Startup is manual by default.

```text
https://github.com/florianwittkamp/home-assistant-apps
```

Adding the repository makes its apps discoverable. Future app releases appear as updates when the app version in config.yaml changes.

Only grant access to trusted users. The tools can change real shopping lists. Treat app options and backups as sensitive. Never include credentials, shopping data or raw logs in issues.

## Maintenance

| Component | Update process |
| --- | --- |
| npm dependencies, Docker base image, GitHub Actions | Dependabot checks weekly. Review Node major upgrades separately against the LTS schedule. |
| OpenAI tunnel client | [Daily check](.github/workflows/tunnel.yml) compares the pinned version and upstream checksums. For a newer release it verifies both Linux archives and opens an issue with a proposed patch. |
| Container builds | [CI](.github/workflows/ci.yml) builds on native AMD64 and ARM64 runners for pull requests, pushes to main and manual runs. CI also checks app configuration and German and English translation coverage. Offline tests check startup, tool discovery and tunnel profile creation. |

Updates require review. Workflows do not publish images, merge changes or deploy to Home Assistant. See the [development notes](bring-mcp/DOCS.md#development) for local tests and updates.

## License

[MIT](LICENSE) for the code and documentation in this repository. Third-party components retain their own licenses.

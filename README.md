# Home Assistant Apps

[![Bring MCP CI](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml)
[![Supported architectures aarch64 and amd64](https://img.shields.io/badge/arch-aarch64%20%7C%20amd64-087e8b)](bring-mcp/config.yaml)

Install apps for Home Assistant OS from this repository and manage updates in the Home Assistant app store.

| App | What it does | Updates |
| --- | --- | --- |
| [Bring MCP](bring-mcp/README.md) | Connects Bring! shopping lists to Assist, ChatGPT or Codex. | [Changelog](bring-mcp/CHANGELOG.md) · [Releases](https://github.com/florianwittkamp/home-assistant-apps/releases) |

## Bring MCP

The app runs the [Bring MCP npm package](https://www.npmjs.com/package/bring-mcp) on Node.js LTS. You can view lists, add or check off items, and manage item details and images. See the [tool catalog](https://github.com/florianwittkamp/bring-mcp#readme) for individual operations.

    Assist → Home Assistant MCP Client → internal HTTP → Bring MCP → Bring! API
    ChatGPT or Codex → OpenAI Secure MCP Tunnel → STDIO → Bring MCP → Bring! API

Enable either connection or both. Home Assistant can discover the MCP server when Assist is enabled. Both use the same Bring! login and share a queue for changes to each list. Assist alone needs no tunnel credentials. Neither connection requires publishing a port to the LAN.

Moving from the beta? [Switch the MCP Client to the stable app](bring-mcp/DOCS.md#moving-from-the-beta).

## Install on Home Assistant OS

Use the button below to open Home Assistant with the repository URL filled in.

[![Add this app repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fflorianwittkamp%2Fhome-assistant-apps)

1. Use the button above and confirm **Add**. Alternatively, open **Settings → Apps → Install app → ⋮ → Repositories** and add the repository URL below.
2. Find **Bring MCP** under **Florian Wittkamp Home Assistant Apps** and choose **Install**. Home Assistant downloads the matching image from GHCR for your architecture.
3. Follow the [configuration guide](bring-mcp/DOCS.md) to connect your Bring! account and choose your connections. Startup is manual by default.

```text
https://github.com/florianwittkamp/home-assistant-apps
```

For unattended use, enable **Start on boot** and **Watchdog** in the app settings. Review the changelog in Home Assistant before updating.

Only grant access to trusted users. The tools can change real shopping lists. Treat app options and backups as sensitive. Never include credentials, shopping data or raw logs in issues.

## Maintenance

| Component | Update process |
| --- | --- |
| npm dependencies, Docker base image, GitHub Actions | Dependabot checks weekly. Review Node major upgrades separately against the LTS schedule. |
| OpenAI tunnel client | [Daily check](.github/workflows/tunnel.yml) compares the pinned version and upstream checksums. For a newer release it verifies both Linux archives and opens an issue with a proposed patch. |
| Container builds | [CI](.github/workflows/ci.yml) builds on native AMD64 and ARM64 runners for pull requests, pushes to main and manual runs. CI also checks app configuration and German and English translation coverage. Offline tests check startup, tool discovery and tunnel profile creation. |

Maintainers start [Release Bring MCP](.github/workflows/release.yml) on main with a new app version. The pipeline publishes tested images to GHCR and checks anonymous access for both architectures before updating store metadata and creating a GitHub release. Installation follows your Supervisor update settings. See the [development notes](bring-mcp/DOCS.md#development) for local tests and updates.

## Container security

Trivy scans OS and application dependencies in each native build. The [daily workflow](.github/workflows/trivy.yml) also pulls the current store version directly from GHCR at 04:37 UTC. Review [code scanning alerts](https://github.com/florianwittkamp/home-assistant-apps/security/code-scanning) by channel and architecture. Fork pull requests only report locally in the workflow logs.

A critical vulnerability with a known fixed version blocks release promotion and fails the daily check. Other findings remain visible for review. A failed daily scan does not change installed apps.

## License

[MIT](LICENSE) for the code and documentation in this repository. Third-party components retain their own licenses.

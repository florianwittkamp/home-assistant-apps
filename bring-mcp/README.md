# Bring MCP for Home Assistant

[![Bring MCP CI](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/florianwittkamp/home-assistant-apps/actions/workflows/ci.yml)
[![App version 0.1.1](https://img.shields.io/badge/Bring_MCP-0.1.1-blue)](config.yaml)
[![Supported architectures aarch64 and amd64](https://img.shields.io/badge/arch-aarch64%20%7C%20amd64-087e8b)](config.yaml)

Run the [Bring MCP server](https://github.com/florianwittkamp/bring-mcp) on Home Assistant OS and connect it to ChatGPT or Codex through an outbound OpenAI Secure MCP Tunnel. The 19 tools can read and change Bring! shopping lists.

[Changelog](CHANGELOG.md)

## Before you install

- Use Home Assistant OS on aarch64 or amd64 with internet access for image downloads.
- Have a Bring! login and access to a workspace that supports [OpenAI Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels).
- Limit workspace access to people you trust with your lists. Treat backups as sensitive.

## First connection

1. [Add the app repository](../README.md#install-on-home-assistant-os) and install **Bring MCP**. The Supervisor needs read access to the repository.
2. [Configure the four options](DOCS.md#configuration) in English or German and start the app manually.
3. Select the tunnel in your MCP client and ask “What are my shopping lists called?” This checks authentication without changing any items.

The tunnel client starts Bring MCP over STDIO. No inbound port is required. This app does not add shopping list entities to Home Assistant.

## Test status

CI checks configuration, both translations, container builds, offline tool discovery and tunnel profile creation. Installation and read-only tunnel access were verified on ARM64 with version 0.1.0. Enable the Supervisor watchdog and automatic startup in the app settings for unattended use. See [development notes](DOCS.md#development) for local tests.

[MIT license](../LICENSE) for this app. Third-party components retain their own licenses.

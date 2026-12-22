## 0.2.0-beta.2

- Show the optional tunnel ID and API key in the app configuration by default. Both are required only when the OpenAI Secure Tunnel is enabled.

## 0.2.0-beta.1

- Connect Bring to Home Assistant Assist through the MCP Client integration, with or without the OpenAI Secure Tunnel.
- The separate beta installation starts in Assist-only mode. To use Assist alone, enable Assist and disable the tunnel. No OpenAI tunnel credentials are needed in this mode.

## 0.1.2

- Switched to the official Home Assistant Alpine 3.24 base with its built-in S6 startup and shutdown handling.
- Kept Node.js 24 LTS and removed npm and the build-time unzip package from the runtime.
- Your Bring! login, tunnel ID and API key stay unchanged. No setup steps are required after the update.

## 0.1.1

- Home Assistant now downloads a prebuilt image for ARM64 or AMD64 from GitHub Container Registry. Installation no longer requires a local Docker build.
- Added the Bring MCP icon and logo to the app store.
- Existing Bring! credentials and tunnel settings remain valid. No configuration changes are required.

## 0.1.0

- Initial release with 19 Bring! tools over the OpenAI Secure MCP Tunnel.
- Added English and German configuration labels and help text.

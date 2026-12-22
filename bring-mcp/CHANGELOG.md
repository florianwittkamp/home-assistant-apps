## 0.2.3

- Fix missing MCP discovery after container startup. Assist now receives the Supervisor connection settings through the Home Assistant base image and can also use its mounted API socket.
- Keep existing Assist and tunnel settings. If Bring MCP is not configured yet, look under Settings → Devices & services → Discovered.

## 0.2.2

- With Assist enabled, confirm Bring MCP under Settings → Devices & services → Discovered instead of entering the server URL manually.
- Keep existing MCP Client entries that use the same URL. New users still choose Bring! Shopping Lists in their conversation agent’s AI tools.
- Turning Assist off and restarting withdraws the discovery message. Tunnel-only installations do not announce a server.

## 0.2.1

- Fix a startup loop when Assist and the OpenAI Secure MCP Tunnel are both enabled. Assist now listens on the app’s bridge address, leaving the loopback address free for the tunnel.
- Keep your existing MCP URL, port and credentials. If you disabled a connection as a workaround, re-enable it after updating.

## 0.2.0

- Connect Bring to Home Assistant Assist through the MCP Client integration, with or without the OpenAI Secure Tunnel.
- Both connections share the same Bring! login and queue updates to each list.
- Existing installations keep their tunnel settings. To use Assist alone, enable Assist and disable the tunnel. The tunnel ID and API key are optional in this mode.
- If you tested Assist in Beta, point the MCP Client at the stable app’s hostname and select Bring! Shopping Lists in your conversation agent.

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

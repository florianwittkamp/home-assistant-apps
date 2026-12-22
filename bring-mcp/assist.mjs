import { announce } from './discovery.mjs';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { readFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { networkInterfaces } from 'node:os';
import { createServer as createSocketServer } from 'node:net';
import { WebStandardStreamableHTTPServerTransport } from '@modelcontextprotocol/server';
import { StdioServerTransport } from '@modelcontextprotocol/server/stdio';
import { BringClient } from 'bring-mcp/build/src/bringClient.js';
import { createBringServer } from 'bring-mcp/build/src/server.js';

// On HA OS, Core uses host networking. Only accept the Docker bridge host.
export function bridge(routes, interfaces = networkInterfaces()) {
  const row = routes.split('\n').map(line => line.split(/\s+/))
    .find(fields => fields[1] === '00000000');
  if (!row || !/^[0-9a-f]{8}$/i.test(row[2]) || row[2] === '00000000') {
    throw new Error('Cannot determine Home Assistant host address');
  }
  const host = [...Buffer.from(row[2], 'hex')].reverse().join('.');
  // tunnel-client owns 127.0.0.1:8080. Never fall back to a wildcard bind.
  const link = interfaces[row[0]]?.find(entry => entry.family === 'IPv4' && !entry.internal);
  if (!link) throw new Error('Cannot determine app bridge address');
  return { host, address: link.address };
}

export function endpoint(client, host) {
  return createServer(async (req, res) => {
    if (req.socket.remoteAddress !== host || req.headers.origin !== undefined) {
      return res.writeHead(403).end();
    }
    if (req.url !== '/mcp') return res.writeHead(404).end();
    if (req.method !== 'POST') return res.writeHead(405, { Allow: 'POST' }).end();

    // Stateless MCP requests need distinct transports. Bring keeps its login
    // and per-list write queue on the shared client across both transports.
    const server = createBringServer(client);
    const abort = new AbortController();
    // The SDK's JSON transport does not propagate Request.signal to tools.
    // Close only this request's MCP server to cancel queued and batch work.
    res.once('close', () => {
      if (!res.writableFinished) {
        abort.abort();
        void server.close();
      }
    });
    try {
      const transport = new WebStandardStreamableHTTPServerTransport({
        sessionIdGenerator: undefined, enableJsonResponse: true,
      });
      await server.connect(transport);
      if (res.destroyed) return;
      const request = new Request('http://localhost/mcp', {
        method: 'POST', headers: req.headers, body: req, duplex: 'half', signal: abort.signal,
      });
      const response = await transport.handleRequest(request);
      const body = await response.text();
      res.writeHead(response.status, Object.fromEntries(response.headers)).end(body);
    } catch {
      if (!res.destroyed) res.writeHead(500).end();
    } finally {
      await server.close();
    }
  });
}

export function tunnelSocket(client) {
  return createSocketServer(socket => {
    const server = createBringServer(client);
    socket.on('close', () => void server.close());
    server.connect(new StdioServerTransport(socket, socket)).catch(() => socket.destroy());
  });
}

if (import.meta.main) {
  const client = new BringClient(process.env.BRING_EMAIL, process.env.BRING_PASSWORD);
  const { host, address } = bridge(readFileSync('/proc/net/route', 'utf8'));
  const http = endpoint(client, host);
  http.listen(8080, address);
  await once(http, 'listening');
  console.error('Assist MCP listening internally on port 8080');
  void announce();
  const profile = process.argv[2];
  if (profile) {
    const path = profile + '/bring.sock';
    const socket = tunnelSocket(client);
    socket.listen(path);
    await once(socket, 'listening');
    const child = spawn('tunnel-client', ['run', '--profile-dir', profile, '--profile', 'bring'], {
      stdio: 'inherit',
      env: { PATH: process.env.PATH, HOME: process.env.HOME, BRING_SOCKET: path,
        CONTROL_PLANE_API_KEY: process.env.CONTROL_PLANE_API_KEY },
    });
    for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => child.kill(signal));
    child.on('exit', code => process.exit(code ?? 1));
  }
}

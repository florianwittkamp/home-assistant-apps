import { request } from 'node:http';
import { hostname } from 'node:os';
import { readFile, rename, rm, writeFile } from 'node:fs/promises';
import { setTimeout as delay } from 'node:timers/promises';

// Use Supervisor's app socket when available, otherwise its authenticated
// HTTP endpoint. Never forward the token to redirects or log response bodies.
export function supervisor(method, path, body, env = process.env) {
  const socketPath = env.SUPERVISOR_SOCKET;
  const token = env.SUPERVISOR_TOKEN;
  if (!socketPath && !token) throw new Error('Supervisor unavailable');
  return new Promise((resolve, reject) => {
    const req = request({
      host: 'supervisor', socketPath, path, method, signal: AbortSignal.timeout(3000),
      headers: {
        'Content-Type': 'application/json',
        ...(!socketPath && { Authorization: 'Bearer ' + token }),
      },
    }, res => {
      let raw = '';
      res.setEncoding('utf8');
      res.on('data', chunk => { raw += chunk; });
      res.on('error', reject);
      res.on('end', () => {
        if (method === 'DELETE' && res.statusCode === 404) return resolve();
        try {
          const result = raw ? JSON.parse(raw) : {};
          if (res.statusCode < 200 || res.statusCode >= 300 || result.result === 'error') {
            throw new Error('Supervisor request failed');
          }
          resolve(result.data ?? result);
        } catch (error) {
          reject(error);
        }
      });
    });
    req.on('error', reject);
    req.end(body && JSON.stringify(body));
  });
}

const validId = id => typeof id === 'string' && /^[a-f0-9-]{32,36}$/i.test(id);

export async function syncDiscovery(enabled, call = supervisor, file = '/data/mcp-discovery-id', host = hostname()) {
  if (enabled) {
    // Supervisor reuses the UUID on repeated sends for this app and service.
    const { uuid } = await call('POST', '/discovery', {
      service: 'mcp', config: { url: 'http://' + host + ':8080/mcp' },
    });
    if (!validId(uuid)) throw new Error('Missing discovery ID');
    await writeFile(file + '.tmp', uuid, { mode: 0o600 });
    await rename(file + '.tmp', file);
    return;
  }
  // Remove only this app's message, never a user's MCP Client entry.
  let id;
  try {
    id = await readFile(file, 'utf8');
  } catch (error) {
    if (error.code === 'ENOENT') return;
    throw error;
  }
  if (!validId(id)) throw new Error('Invalid stored discovery ID');
  await call('DELETE', '/discovery/' + id);
  await rm(file, { force: true });
}

export async function announce() {
  if (!process.env.SUPERVISOR_SOCKET && !process.env.SUPERVISOR_TOKEN) return;
  for (const wait of [0, 2000, 10000, 60000]) {
    if (wait) await delay(wait);
    try {
      await syncDiscovery(true);
      console.error('Assist MCP discovery registered');
      return;
    } catch {
      console.error('Assist MCP discovery unavailable; manual setup remains available');
    }
  }
}

if (import.meta.main && process.argv[2] === 'remove') {
  await syncDiscovery(false).catch(() => {
    console.error('Could not withdraw Assist MCP discovery; will retry on next start');
  });
}

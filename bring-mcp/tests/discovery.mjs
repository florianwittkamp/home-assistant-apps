import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import assert from 'node:assert/strict';

const server = spawn('bring-mcp', [], {
  env: { PATH: process.env.PATH, BRING_EMAIL: 'test@example.org', BRING_PASSWORD: 'fake' },
  timeout: 10000,
});
const send = (message) => server.stdin.write(JSON.stringify({ jsonrpc: '2.0', ...message }) + '\n');
const lines = createInterface({ input: server.stdout });
try {
  send({ id: 1, method: 'initialize', params: {
    protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'test', version: '1' },
  } });
  let count;
  for await (const line of lines) {
    const response = JSON.parse(line);
    assert.ok(!response.error);
    if (response.id === 1) {
      send({ method: 'notifications/initialized' });
      send({ id: 2, method: 'tools/list', params: {} });
    } else if (response.id === 2) {
      count = new Set(response.result.tools.map(tool => tool.name)).size;
      break;
    }
  }
  assert.equal(count, 19);
  console.log('Discovered 19 unique MCP tools');
} finally {
  server.kill();
}

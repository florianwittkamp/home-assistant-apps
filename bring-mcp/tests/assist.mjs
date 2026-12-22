import { test } from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import { endpoint, bridge, tunnelSocket } from '../assist.mjs';

test('bind only the default bridge and leave loopback to the tunnel', () => {
  const routes = 'eth0\t00000000\t01201EAC\t0003';
  const loopback = { family: 'IPv4', internal: true, address: '127.0.0.1' };
  const link = { family: 'IPv4', internal: false, address: '172.30.33.4' };
  assert.deepEqual(bridge(routes, { lo: [loopback], eth0: [link] }),
    { host: '172.30.32.1', address: link.address });
  assert.throws(() => bridge('', {}));
  assert.throws(() => bridge(routes, { lo: [loopback] }));
  assert.throws(() => bridge(routes, { eth0: [loopback] }));
});

test('requests from other containers are refused', async t => {
  const http = endpoint({}, '172.30.32.1');
  http.listen(0, '127.0.0.1');
  await once(http, 'listening');
  t.after(() => http.close());
  const response = await fetch('http://127.0.0.1:' + http.address().port + '/mcp', { method: 'POST' });
  assert.equal(response.status, 403);
});

test('Assist and tunnel discover the same tools', { timeout: 10000 }, async t => {
  let calls = 0;
  const client = { async loadLists() { calls++; return { lists: [] }; } };
  const http = endpoint(client, '127.0.0.1');
  http.listen(0, '127.0.0.1');
  await once(http, 'listening');
  t.after(() => http.close());
  const url = 'http://127.0.0.1:' + http.address().port + '/mcp';
  const init = { jsonrpc: '2.0', id: 1, method: 'initialize', params: {
    protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'test', version: '1' },
  }};
  const ready = { jsonrpc: '2.0', method: 'notifications/initialized' };
  const list = { jsonrpc: '2.0', id: 2, method: 'tools/list', params: {} };
  const post = message => fetch(url, {
    method: 'POST', body: JSON.stringify(message),
    headers: { 'Content-Type': 'application/json', Accept: 'application/json, text/event-stream' },
  });
  assert.equal((await fetch(url, { headers: { Origin: 'https://example.org' } })).status, 403);
  assert.equal((await fetch(url)).status, 405);
  assert.ok((await (await post(init)).json()).result.serverInfo);
  assert.equal((await post(ready)).status, 202);
  const names = response => response.result.tools.map(tool => tool.name);
  const tools = names(await (await post(list)).json());
  assert.equal(new Set(tools).size, 19);

  const call = { jsonrpc: '2.0', id: 3, method: 'tools/call', params: { name: 'loadLists', arguments: {} } };
  assert.deepEqual((await (await post(call)).json()).result.structuredContent, { lists: [] });

  const socket = tunnelSocket(client);
  const path = '/tmp/bring-test-' + crypto.randomUUID();
  socket.listen(path);
  await once(socket, 'listening');
  t.after(() => socket.close());
  const relay = spawn(process.execPath, ['relay.mjs'], { env: { BRING_SOCKET: path } });
  t.after(() => relay.kill());
  const lines = createInterface({ input: relay.stdout })[Symbol.asyncIterator]();
  const send = msg => relay.stdin.write(JSON.stringify(msg) + '\n');
  send(init);
  assert.ok(JSON.parse((await lines.next()).value).result.serverInfo);
  send(ready);
  send(list);
  assert.deepEqual(names(JSON.parse((await lines.next()).value)), tools);
  send(call);
  assert.deepEqual(JSON.parse((await lines.next()).value).result.structuredContent, { lists: [] });
  assert.equal(calls, 2);
});

test('disconnecting Assist cancels an active tool call', { timeout: 5000 }, async t => {
  const { requestSignal } = await import('bring-mcp/build/src/cancellation.js');
  const started = Promise.withResolvers();
  const finish = Promise.withResolvers();
  const http = endpoint({
    async loadLists() {
      started.resolve(requestSignal.getStore());
      await finish.promise;
      return { lists: [] };
    },
  }, '127.0.0.1');
  http.listen(0, '127.0.0.1');
  await once(http, 'listening');
  t.after(() => {
    finish.resolve();
    http.close();
  });
  const controller = new AbortController();
  const response = fetch('http://127.0.0.1:' + http.address().port + '/mcp', {
    signal: controller.signal, method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json, text/event-stream' },
    body: JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'tools/call',
      params: { name: 'loadLists', arguments: {} } }),
  });
  const signal = await started.promise;
  const cancelled = once(signal, 'abort', { signal: AbortSignal.timeout(1000) });
  controller.abort();
  await assert.rejects(response, { name: 'AbortError' });
  await cancelled;
});

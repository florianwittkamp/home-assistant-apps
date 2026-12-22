import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { supervisor, syncDiscovery } from '../discovery.mjs';

const uuid = '0123456789abcdef0123456789abcdef';

async function fixture(t) {
  const dir = await mkdtemp('/tmp/bring-discovery-');
  t.after(() => rm(dir, { recursive: true, force: true }));
  return dir + '/id';
}

test('Supervisor receives only the internal URL, reuses the ID and withdraws once', async t => {
  const file = await fixture(t);
  const calls = [];
  const server = createServer(async (req, res) => {
    let body = '';
    for await (const chunk of req) body += chunk;
    calls.push([req.method, req.url, body && JSON.parse(body), req.headers.authorization]);
    res.end(JSON.stringify({ result: 'ok', data: { uuid } }));
  });
  const socket = '/tmp/' + crypto.randomUUID() + '.sock';
  server.listen(socket);
  await once(server, 'listening');
  t.after(() => server.close());
  const call = (method, path, body) => supervisor(method, path, body, {
    SUPERVISOR_SOCKET: socket, SUPERVISOR_TOKEN: 'unused',
  });
  for (const enabled of [false, true, true, false, false]) {
    await syncDiscovery(enabled, call, file, 'example-bring-mcp');
  }
  const post = ['POST', '/discovery', {
    service: 'mcp', config: { url: 'http://example-bring-mcp:8080/mcp' },
  }, undefined];
  assert.deepEqual(calls, [post, post, ['DELETE', '/discovery/' + uuid, '', undefined]]);
});

test('failed registration or removal keeps the last valid discovery ID for retry', async t => {
  const file = await fixture(t);
  await syncDiscovery(true, async () => ({ uuid }), file);
  await assert.rejects(syncDiscovery(true, async () => ({ uuid: '../bad' }), file));
  await assert.rejects(syncDiscovery(false, async () => { throw new Error('offline'); }, file));
  assert.equal(await readFile(file, 'utf8'), uuid);
  await syncDiscovery(false, async () => {}, file);
  await assert.rejects(readFile(file), { code: 'ENOENT' });
});

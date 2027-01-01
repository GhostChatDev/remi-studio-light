// The first real door: server.mjs, spoken to in lines, in both eras of the protocol.
import assert from 'node:assert/strict';
import { existsSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { App, STUDIO, app, folder, inStudio, running, until, withTools } from './helper.mjs';

const WORK = `slow-work-${process.pid}`;                 // no other program on this machine has this word
const T = new URL('../', import.meta.url).href;
// Tools only a test wants: one that works for long and starts a program, one that breaks, one with a picture, one that keeps something.
const EXTRA = withTools({
  slow: `import { run } from '${T}lib/run.mjs';
export default { name: 'slow', says: 'Takes long.', anywhere: true, ops: { go: { says: 'goes', args: { s: { type: 'number', says: 'seconds' } }, example: {}, run: async (ctx, { s = 60 }) => {
  ctx.progress('half way'); console.log('noise on stdout');
  await run(process.execPath, ['-e', \`setTimeout(() => {}, \${s * 1000}) // slow-work-${process.pid}\`], { signal: ctx.signal, limit: 90000 }); return 'done'; } },
  broken: { says: 'breaks', args: {}, example: {}, run: () => { throw new TypeError('oh no'); } },
  shot: { says: 'a picture', args: {}, example: {}, reads: true, run: () => ({ text: 'here', pictures: ['${join(STUDIO, 'nothing.png').replaceAll('\\', '/')}', process.env.SHOT] }) } } };`,
});
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==', 'base64');

for (const version of ['2024-11-05', '2025-03-26', '2025-06-18', '2025-11-25']) {
  test(`the handshake of ${version}`, async () => {
    const a = await app('old', { version });
    const { result } = a.greeting;
    assert.equal(result.protocolVersion, version);
    assert.ok(result.capabilities.tools && result.capabilities.resources && result.serverInfo.name && result.instructions);
    const list = (await a.send('tools/list')).result;
    assert.ok(list.tools.some((t) => t.name === 'handbook'));
    assert.equal(list.resultType, undefined, 'the words of the new era stay out');
    assert.deepEqual((await a.send('ping')).result, {});
    assert.match((await a.call('help')).text, /handbook/);
    assert.equal(await a.end(), 0);
  });
}

test('a version nobody knows gets the newest one with a handshake', async () => {
  const a = await app('old', { version: '1999-01-01' });
  assert.equal(a.greeting.result.protocolVersion, '2025-11-25');
  await a.end();
});

test('the era without a session: every request stands alone', async () => {
  const a = await app('new');
  const list = (await a.send('tools/list')).result;                              // the very first word, no hello
  assert.deepEqual([list.resultType, list.cacheScope, Number.isInteger(list.ttlMs)], ['complete', 'public', true]);
  const found = (await a.send('server/discover')).result;
  assert.deepEqual([found.resultType, found.supportedVersions, Number.isInteger(found.ttlMs), found.cacheScope], ['complete', ['2026-07-28'], true, 'public']);
  assert.ok(found.capabilities.tools && found._meta['io.modelcontextprotocol/serverInfo'].version && found.instructions);
  const help = (await a.send('tools/call', { name: 'help', arguments: {} })).result;
  assert.deepEqual([help.resultType, help.isError, help.ttlMs], ['complete', false, undefined]);
  assert.equal((await a.send('ping')).error.code, -32601);
  assert.equal((await a.send('initialize')).error.code, -32601);
  await a.end();
});

test('a version that is not spoken: -32022, with what is', async () => {
  const a = await app('new', { version: '2030-01-01' });
  const { error } = await a.send('tools/list');
  assert.deepEqual([error.code, error.data], [-32022, { supported: ['2026-07-28'], requested: '2030-01-01' }]);
  await a.end();
});

test('both eras through one line, and neither is refused', async () => {
  const a = new App('');
  assert.equal((await a.send('tools/list')).error.code, -32602, 'without hello and without a version: said, not guessed');
  assert.equal((await a.send('server/discover')).error.code, -32602);
  const meta = { 'io.modelcontextprotocol/protocolVersion': '2026-07-28', 'io.modelcontextprotocol/clientCapabilities': {} };
  assert.equal((await a.send('tools/list', { _meta: { ...meta, 'io.modelcontextprotocol/clientCapabilities': undefined } })).error.code, -32602);
  assert.equal((await a.send('initialize', { protocolVersion: '2025-06-18' })).result.protocolVersion, '2025-06-18');
  assert.equal((await a.send('tools/list', { _meta: meta })).result.resultType, 'complete');
  assert.equal((await a.send('tools/list')).result.resultType, undefined);
  await a.end();
});

test('faults of the protocol are errors, a no of a tool is a result', async () => {
  const a = await app('old', { tools: EXTRA });
  assert.equal((await a.send('tools/call', { name: 'handbok' })).error.code, -32602);
  assert.equal((await a.send('tools/call', { name: 'help', arguments: [] })).error.code, -32602);
  assert.equal((await a.send('no/such')).error.code, -32601);
  a.raw('{"jsonrpc":');
  a.raw('5');
  a.raw('');
  a.tell('notifications/nothing');
  a.raw('{"jsonrpc":"2.0","id":77,"result":{}}');
  const no = await a.call('handbook', { op: 'finf', words: 'x' });
  assert.equal(no.red, true);
  assert.match(no.text, /no op "finf".* Did you mean "find"/);
  const example = await a.call('handbook', { op: 'read', wat: '36' });
  assert.match(example.text, /Did you mean "what"/);
  assert.match(example.text, /handbook \{"op":"read","what":"36 §2"\}/, 'with an example as an app sends it');
  const broken = await a.call('slow', { op: 'broken' });
  assert.deepEqual([broken.red, broken.text.split('\n').length], [true, 1], 'one line, no list of calls');
  assert.match(broken.text, /oh no/);
  assert.deepEqual(a.lines.filter((l) => l.id === undefined).map((l) => l.error.code), [-32700, -32600]);
  await a.end();
});

test('several requests in one line (2025-03-26) come back in one line', async () => {
  const a = await app('old', { version: '2025-03-26' });
  a.raw('[{"jsonrpc":"2.0","id":"x","method":"ping"},{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":9}},{"jsonrpc":"2.0","id":"y","method":"tools/list"}]');
  assert.ok(await until(() => Array.isArray(a.lines.at(-1))));
  assert.deepEqual(a.lines.at(-1).map((m) => m.id), ['x', 'y']);
  await a.end();
});

test('cancelling really stops the work, and no answer comes', async (t) => {
  for (const era of ['old', 'new']) {
    const a = await app(era, { tools: EXTRA });
    t.after(() => a.child.exitCode ?? a.kill());               // also when it did not stop: the next test counts programs too
    a.send('tools/call', { name: 'slow', arguments: { op: 'go' } }, 'long');
    assert.ok(await until(() => running(WORK).length === 1), 'it works');
    a.tell('notifications/cancelled', { requestId: 'nothing' });
    a.tell('notifications/cancelled', { requestId: 'long' });
    assert.ok(await until(() => running(WORK).length === 0, 2000), 'it is gone');
    assert.match((await a.call('help')).text, /handbook/, 'the server goes on');
    assert.ok(!a.lines.some((l) => l.id === 'long'));
    await a.end();
  }
});

test('who asks for progress hears of it after 2 s, never after the answer', async () => {
  const a = await app('old', { tools: EXTRA });
  const quick = a.call('help', {}, { _meta: { progressToken: 'q' } });
  const plain = a.call('slow', { op: 'go', s: 2.5 });
  const slow = a.call('slow', { op: 'go', s: 4.5 }, { _meta: { progressToken: 0 } });
  await Promise.all([quick, plain, slow]);
  const said = a.lines.filter((l) => l.method === 'notifications/progress').map((l) => l.params);
  assert.equal(said.length, 2);
  assert.ok(said.every((p) => p.progressToken === 0 && p.message === 'half way') && said[1].progress > said[0].progress);
  assert.ok(a.lines.at(-1).result, 'the answer is the last word');
  assert.match(a.err, /noise on stdout/, 'what a tool prints goes to stderr');
  await a.end();
});

test('a picture comes as a picture and as its path', async () => {
  const shot = join(folder({ 'a.png': PNG }), 'a.png');
  const a = await app('old', { tools: EXTRA, env: { SHOT: shot } });
  const { content, text } = await a.call('slow', { op: 'shot' });
  assert.ok(text.includes(`picture: ${shot}`));
  assert.deepEqual(content.slice(1), [{ type: 'image', data: PNG.toString('base64'), mimeType: 'image/png' }]);
  await a.end();
});

test('when the app closes the line the server goes at once and takes its programs along', async () => {
  for (const way of ['close', 'SIGTERM']) {
    const a = await app('old', { tools: EXTRA });
    a.send('tools/call', { name: 'slow', arguments: { op: 'go' } });
    assert.ok(await until(() => running(WORK).length === 1));
    const began = Date.now();
    if (way === 'close') a.child.stdin.end(); else a.child.kill(way);
    assert.equal(await a.ended, 0);
    assert.ok(Date.now() - began < 1500);
    assert.ok(await until(() => running(WORK).length === 0, 1000), way);
  }
});

test('resources: the chapters, and the parts of one', { skip: !inStudio && 'no handbook here' }, async () => {
  const a = await app('new', { cwd: STUDIO });
  const [page] = (await a.send('resources/list')).result.resources;
  const all = (await a.send('resources/read', { uri: page.uri })).result;
  assert.deepEqual([all.resultType, Number.isInteger(all.ttlMs)], ['complete', true]);
  assert.equal(all.contents[0].text.split('\n').filter((l) => /^\d\d \|/.test(l)).length, readdirSync(STUDIO).filter((f) => /^\d\d-.*\.md$/.test(f)).length);
  assert.equal((await a.send('resources/templates/list')).result.resourceTemplates.length, 1);
  assert.match((await a.send('resources/read', { uri: 'studio://handbook/36' })).result.contents[0].text, /36 §2 \| lines \d+-\d+/);
  for (const uri of ['studio://handbook/99', 'file:///etc/passwd', undefined]) assert.equal((await a.send('resources/read', { uri })).error.code, -32602);
  await a.end();
  const b = await app('old');
  assert.equal((await b.send('resources/read', { uri: 'studio://x' })).error.code, -32002);
  await b.end();
});

test('only node is needed: no packages, no build', () => {
  assert.ok(!existsSync(join(EXTRA, 'package.json')) && !existsSync(join(EXTRA, 'node_modules')));
});

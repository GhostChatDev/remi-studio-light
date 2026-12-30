#!/usr/bin/env node
// The same tools for an app that speaks MCP (stdin and stdout):   node mcp.mjs       env REMI_GAMES=<folder for new games>, GODOT=<program>
import { mkdirSync, readFileSync } from 'node:fs';
import { schemaOf } from './tools/godot/lib/args.mjs';
import { TOOLS, killAll, short, use } from './light/tools.mjs';

console.log = console.info = console.debug = console.error;                // stdout belongs to the protocol
if (process.env.REMI_GAMES) { mkdirSync(process.env.REMI_GAMES, { recursive: true }); process.chdir(process.env.REMI_GAMES); }

const VERSIONS = ['2024-11-05', '2025-03-26', '2025-06-18', '2025-11-25'];
const open = new Map();
const send = (message) => process.stdout.write(`${JSON.stringify({ jsonrpc: '2.0', ...message })}\n`);

const entry = (t) => ({
  name: t.name,
  description: t.says,
  inputSchema: {
    type: 'object',
    properties: Object.fromEntries(Object.entries(t.args).map(([k, r]) => [k, { ...schemaOf(r), description: r.says }])),
    required: Object.keys(t.args).filter((k) => t.args[k].required),
  },
});

async function call(params, signal) {
  let n = 0;
  const token = params._meta?.progressToken;
  const progress = (message) => { if (token !== undefined) send({ method: 'notifications/progress', params: { progressToken: token, progress: ++n, message } }); };
  const answer = short(await use(params.name, params.arguments ?? {}, { door: 'mcp', signal, progress }));
  const pictures = answer.pictures.map((p) => ({ type: 'image', data: readFileSync(p).toString('base64'), mimeType: 'image/png' }));
  const text = [answer.text, ...answer.pictures.map((p) => `picture: ${p}`), ...(answer.all_in ? [`all of it: ${answer.all_in}`] : [])].join('\n');
  return { content: [{ type: 'text', text }, ...pictures], isError: !answer.ok };
}

async function handle(line) {
  let message;
  try { message = JSON.parse(line); } catch { return send({ id: null, error: { code: -32700, message: 'Parse error' } }); }
  const { id, method, params = {} } = message ?? {};
  if (id === undefined) { if (method === 'notifications/cancelled') open.get(params.requestId)?.abort(); return; }
  if (method === 'initialize') return send({ id, result: { protocolVersion: VERSIONS.includes(params.protocolVersion) ? params.protocolVersion : VERSIONS.at(-1), capabilities: { tools: {} }, serverInfo: { name: 'remi-studio-light', version: '1.0.0' }, instructions: 'Makes small Godot 4 games that play. start_game, change the game as its AGENTS.md says, check_game, look.' } });
  if (method === 'ping') return send({ id, result: {} });
  if (method === 'tools/list') return send({ id, result: { tools: TOOLS.map(entry) } });
  if (method !== 'tools/call') return send({ id, error: { code: -32601, message: `Method not found: ${method}` } });
  const stop = new AbortController();
  open.set(id, stop);
  try { const result = await call(params, stop.signal); if (!stop.signal.aborted) send({ id, result }); }
  catch (error) { if (!stop.signal.aborted) send({ id, error: { code: -32603, message: error?.message ?? String(error) } }); }
  finally { open.delete(id); }
}

let rest = '', busy = new Set();
const end = () => Promise.allSettled([...busy]).then(() => { killAll(); process.stdout.write('', () => process.exit(0)); });
process.stdin.setEncoding('utf8');
process.stdin.on('data', (part) => {
  const lines = (rest + part).split('\n');
  rest = lines.pop();
  for (const line of lines) if (line.trim()) { const one = handle(line).finally(() => busy.delete(one)); busy.add(one); }
});
process.stdin.on('end', () => { for (const stop of open.values()) stop.abort(); end(); });
process.on('SIGTERM', () => { killAll(); process.exit(0); });

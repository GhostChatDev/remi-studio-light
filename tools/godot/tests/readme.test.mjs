// README.md and the settings for the apps: true to the tools, right in form, and they really start the server.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, STUDIO, inStudio, read } from './helper.mjs';
import { load } from '../lib/registry.mjs';
import { page } from '../table.mjs';

const readme = read(HERE, 'README.md');
const only = { skip: !inStudio && 'the settings lie in the studio' };

test('the table is made from the tools (node tools/godot/table.mjs)', async () => {
  assert.equal(readme, await page(readme));
  for (const name of (await load()).keys()) assert.ok(readme.includes(`| \`${name}\` |`), name);
});

/** The few forms of TOML that our file uses. */
const toml = (text) => Object.fromEntries(text.trim().split(/\n(?=\[)/).map((part) => {
  const [head, ...lines] = part.split('\n');
  return [/^\[([\w.]+)\]$/.exec(head)[1], Object.fromEntries(lines.filter(Boolean).map((l) => { const [, k, v] = /^(\w+) = (.+)$/.exec(l); return [k, JSON.parse(v)]; }))];
}));

// This folder is Remi Studio Light: its apps start its own door, "remi" (mcp.mjs). A game made from it starts the full server (tests/light.test.mjs).
const APPS = {
  '.mcp.json': (t) => JSON.parse(t).mcpServers.remi,
  '.cursor/mcp.json': (t) => JSON.parse(t).mcpServers.remi,
  '.vscode/mcp.json': (t) => { const s = JSON.parse(t).servers.remi; assert.equal(s.type, 'stdio'); return s; },
  '.codex/config.toml': (t) => toml(t)['mcp_servers.remi'],
  '.gemini/settings.json': (t) => JSON.parse(t).mcpServers.remi,
  'opencode.json': (t) => { const s = JSON.parse(t).mcp.remi; assert.deepEqual([s.type, Array.isArray(s.command)], ['local', true]); return { command: s.command[0], args: s.command.slice(1) }; },
};
for (const [file, get] of Object.entries(APPS)) {
  test(`${file} starts the server from the folder of the project`, only, () => {
    const text = read(STUDIO, file);
    const { command, args } = get(text);
    assert.equal(command, 'node');
    assert.ok(args.every((a) => !/^([a-z]:|\/|~)/i.test(a)), 'no path of one machine');
    const got = spawnSync(process.execPath, args.map((a) => a.replace('${workspaceFolder}', join(STUDIO))), { cwd: STUDIO, input: '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}\n', encoding: 'utf8', timeout: 20_000 });
    assert.equal(JSON.parse(got.stdout).result.serverInfo.name, 'remi-studio-light');
    assert.ok(readme.includes(`\`${file}\``), 'the README names it');
  });
}

test('chapter 44 and the starter name only ops and keys that exist', only, async () => {
  const tools = await load(), page44 = read(STUDIO, '44-GODOT-TOOLS-FOR-AI.md'), starter = read(STUDIO, 'starters', 'side-action', 'AGENTS.md');
  const said = [...`${page44}\n${starter}`.matchAll(/`([a-z]+) ([a-z_]+)((?: [^`]*)?)`/g)].filter(([, tool]) => tools.has(tool));
  assert.ok(said.length >= 15, `${said.length} named`);
  for (const [all, tool, op, rest] of said) {
    assert.ok(tools.get(tool).ops?.[op], `${all}: ${tool} has no op ${op}`);
    for (const [, key] of rest.matchAll(/ (\w+)=/g)) assert.ok(tools.get(tool).ops[op].args[key], `${all}: no key ${key}`);
  }
});

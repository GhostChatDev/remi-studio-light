#!/usr/bin/env node
// The plain command:   node studio.mjs                      the tools, one line each
//                      node studio.mjs TOOL '{json}'        or  node studio.mjs TOOL @args.json
//                      node studio.mjs --wait JOB           goes on waiting for long work
// The answer is one line of JSON: { ok, text, pictures?, all_in?, running?, next? }. Exit code: 0 good, 1 red or refused, 2 not understood, 127 no Godot.
// Long work runs on by itself after 90 s (env REMI_WAIT, seconds), so no command is cut off; `next` says how to get its answer.
import { spawn } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, renameSync, statSync, writeFileSync } from 'node:fs';
import { basename, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { alive, cache, sleep } from './tools/godot/lib/files.mjs';
import { TOOLS, killAll, list, quoted, short, use } from './light/tools.mjs';

const SELF = fileURLToPath(import.meta.url);
const WAIT = Number(process.env.REMI_WAIT ?? 90) * 1000;
const jobs = () => cache('light-jobs');
const MOST = 1_000_000;

const say = (answer, code) => {
  const out = Object.fromEntries(Object.entries(answer).filter(([k, v]) => k !== 'code' && !(Array.isArray(v) && !v.length)));
  process.exitCode = code;
  process.stdout.write(`${JSON.stringify(out)}\n`);
};

/** The file of @args.json: an ordinary one and not large, so nothing endless is read. */
function fileOf(path) {
  let s;
  try { s = statSync(path); } catch (error) { throw new Error(`The file ${path} can not be read: ${error.code}`); }
  if (!s.isFile() || s.size > MOST) throw new Error(`${path} must be an ordinary file of at most ${MOST / 1e6} MB.`);
  return readFileSync(path, 'utf8');
}

function read(word) {
  if (word === undefined) return {};
  let data;
  const text = word.startsWith('@') ? fileOf(word.slice(1)) : word;
  try { data = JSON.parse(text); } catch (error) { throw new Error(`The arguments are not JSON: ${error.message}`); }
  if (typeof data !== 'object' || data === null || Array.isArray(data)) throw new Error('The arguments must be an object: {"key": value}.');
  return data;
}

const put = (file, text) => { writeFileSync(`${file}.new`, text); renameSync(`${file}.new`, file); };

/** The other process: does the work and writes down what it says. */
async function work(desk) {
  const { name, given, cwd } = JSON.parse(readFileSync(join(desk, 'job.json'), 'utf8'));
  const stop = new AbortController();
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => { killAll(); process.exit(1); });
  const answer = await use(name, given, { cwd, signal: stop.signal, progress: (text) => put(join(desk, 'progress'), String(text)) });
  killAll();
  put(join(desk, 'answer.json'), JSON.stringify(short(answer)));
}

async function wait(desk) {
  const until = Date.now() + WAIT;
  const answerFile = join(desk, 'answer.json');
  for (;;) {
    if (existsSync(answerFile)) { const answer = JSON.parse(readFileSync(answerFile, 'utf8')); return say(answer, answer.code); }
    const { pid } = JSON.parse(readFileSync(join(desk, 'job.json'), 'utf8'));
    if (pid && !alive(pid)) { await sleep(200); if (!existsSync(answerFile)) return say({ ok: false, text: 'The work was stopped before it was done. Call the tool again.' }, 1); continue; }
    if (Date.now() >= until) break;
    await sleep(200);
  }
  const progress = existsSync(join(desk, 'progress')) ? readFileSync(join(desk, 'progress'), 'utf8') : 'still working';
  return say({ ok: true, running: basename(desk), text: `Not done yet: ${progress}. The work goes on.`, next: `node ${quoted(SELF)} --wait ${basename(desk)}` }, 0);
}

async function main([name, word]) {
  if (!name || name === '--help' || name === 'list') return say({ ok: true, text: `${list()}\nRun one: node ${quoted(SELF)} TOOL '{json}' (or @file.json). Keys: help '{"tool":"look"}'` }, 0);
  if (name === '--work') return work(word);
  if (name === '--wait') {
    const desk = join(jobs(), basename(word ?? ''));
    return existsSync(join(desk, 'job.json')) ? wait(desk) : say({ ok: false, text: `There is no job "${word}".` }, 2);
  }
  let given;
  try { given = read(word); } catch (error) { return say({ ok: false, text: error.message }, 2); }
  const tool = TOOLS.find((t) => t.name === name);
  if (!tool?.long) { const answer = short(await use(name, given)); return say(answer, answer.code); }
  const desk = mkdtempSync(join(jobs(), 'job-'));
  const job = { name, given, cwd: process.cwd() };
  writeFileSync(join(desk, 'job.json'), JSON.stringify(job));
  const child = spawn(process.execPath, [SELF, '--work', desk], { detached: true, stdio: 'ignore' });
  put(join(desk, 'job.json'), JSON.stringify({ ...job, pid: child.pid }));
  child.unref();
  return wait(desk);
}

await main(process.argv.slice(2));

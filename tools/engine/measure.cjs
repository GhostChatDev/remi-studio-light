// Compares web templates: exports the bench with each, plays it in a real browser and prints a table.
//   node tools/engine/measure.cjs <template.zip> [more.zip ...] [--again 3] [--full official.zip] [--write]
// --full   the official web_nothreads_release.zip: which of its classes does a template not have?
// --write  puts that list as "gone" and "members" into the json beside the template; tools/web/web.gd reads it.
// The templates take turns, so that a busy machine is unfair to all of them alike. Needs Godot, playwright and a Chromium.
const { execFileSync } = require('child_process')
const fs = require('fs'), http = require('http'), os = require('os'), path = require('path'), zlib = require('zlib')

const GODOT = process.env.GODOT || 'godot'
const PRESET = template => `[preset.0]
name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path=""
script_export_mode=2
[preset.0.options]
custom_template/release="${template}"
variant/thread_support=false
vram_texture_compression/for_desktop=true
html/canvas_resize_policy=2
`
const middle = list => [...list].sort((a, b) => a - b)[list.length >> 1]
const mb = bytes => (bytes / 1e6).toFixed(2)

/** Size on the disk and on the line. Brotli 11 is what hosts do that press their files once. */
function sizes(file) {
  const wasm = execFileSync('unzip', ['-p', file, 'godot.wasm'], { maxBuffer: 1 << 28 })
  const brotli = q => zlib.brotliCompressSync(wasm, { params: { [zlib.constants.BROTLI_PARAM_QUALITY]: q, [zlib.constants.BROTLI_PARAM_LGWIN]: 24, [zlib.constants.BROTLI_PARAM_SIZE_HINT]: wasm.length } }).length
  return { zip: fs.statSync(file).size, wasm: wasm.length, gzip: zlib.gzipSync(wasm, { level: 9 }).length, brotli: brotli(11) }
}

/** What the full engine has and this one has not: whole classes, and members that no class here has any more. */
function lacking(all, here) {
  const still = new Set([...here.values()].flat())
  const gone = [...all.keys()].filter(c => !here.has(c)).sort()
  const members = [...all].filter(([c]) => here.has(c)).flatMap(([, names]) => names).filter(m => !m.startsWith('_') && !still.has(m))
  return { gone, members: [...new Set(members)].sort() }
}

function exported(template, work, number) {
  const project = path.join(work, `bench${number}`), out = path.join(work, `web${number}`)
  fs.cpSync(path.join(__dirname, 'bench'), project, { recursive: true })
  fs.rmSync(path.join(project, '.gdignore'), { force: true })
  fs.writeFileSync(path.join(project, 'export_presets.cfg'), PRESET(path.resolve(template)))
  fs.mkdirSync(out)
  const env = { ...process.env, XDG_DATA_HOME: path.join(work, 'xdg') }
  execFileSync(GODOT, ['--headless', '--path', project, '--import'], { env, stdio: 'ignore' })
  const said = execFileSync(GODOT, ['--headless', '--path', project, '--export-release', 'Web', path.join(out, 'index.html')], { env, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
  if (!fs.existsSync(path.join(out, 'index.wasm'))) throw new Error('nothing was exported:\n' + said)
  return out
}

function serve(root) {
  const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' }
  const server = http.createServer((q, r) => {
    const file = path.join(root, path.normalize(q.url.split('?')[0]).replace(/\/$/, '/index.html'))
    if (!file.startsWith(root) || !fs.existsSync(file)) { r.writeHead(404); return r.end() }
    r.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' })
    fs.createReadStream(file).pipe(r)
  })
  return new Promise(done => server.listen(0, '127.0.0.1', () => done(server)))
}

/** One visit with an empty cache: time until the first line of the game, then the numbers it prints. */
async function visit(chromium, out) {
  const server = await serve(out), browser = await chromium.launch()
  try {
    const page = await browser.newPage({ viewport: { width: 640, height: 360 } }), seen = { bad: [], bench: {}, classes: new Map() }
    const from = Date.now()
    await new Promise((done, stop) => {
      setTimeout(() => stop(new Error('no end after 10 minutes')), 600000).unref()
      page.on('pageerror', e => stop(e))
      page.on('console', m => {
        const text = m.text(), bench = /^BENCH (\w+) ([\d.]+)/.exec(text)
        if (m.type() === 'error') seen.bad.push(text)
        if (text === 'STARTED') seen.start = Date.now() - from
        if (text.startsWith('CLASS ')) { const [, name, members] = text.split(' '); seen.classes.set(name, (members || '').split(',').filter(Boolean)) }
        if (bench && bench[1] === 'done') done()
        else if (bench) seen.bench[bench[1]] = +bench[2]
      })
      page.goto(`http://127.0.0.1:${server.address().port}/`).catch(stop)
    })
    return seen
  } finally { await browser.close(); server.close() }
}

async function main(argv) {
  const value = (name, other) => { const at = argv.indexOf(name); return at < 0 ? other : argv.splice(at, 2)[1] }
  const again = +value('--again', 3), full = value('--full', ''), write = argv.includes('--write')
  const templates = argv.filter(a => a !== '--write')
  if (!templates.length) { console.log(fs.readFileSync(__filename, 'utf8').split('\n').slice(0, 5).join('\n')); return 2 }
  if (full && !templates.includes(full)) templates.unshift(full)
  let chromium
  try { ({ chromium } = require('playwright')) } catch { console.log('missing playwright: npm install playwright in a folder of its own, then NODE_PATH=<that folder>/node_modules'); return 2 }
  const work = fs.mkdtempSync(path.join(os.tmpdir(), 'webengine-'))
  try {
    const rows = templates.map((file, i) => ({ file, sizes: sizes(file), out: exported(file, work, i), runs: [] }))
    for (let i = 0; i < again; i++) for (const row of rows) { row.runs.push(await visit(chromium, row.out)); console.error(`${path.basename(row.file)} run ${i + 1}: started after ${row.runs[i].start} ms`, JSON.stringify(row.runs[i].bench), row.runs[i].bad.slice(0, 3).join(' | ')) }
    const parts = [...new Set(rows.flatMap(r => Object.keys(r.runs[0].bench)))]
    console.log(['template', 'zip MB', 'wasm MB', 'gzip MB', 'brotli MB', 'start ms', ...parts.map(p => p + ' steps/s')].join(' | '))
    for (const row of rows) {
      const s = row.sizes, speed = parts.map(p => { const all = row.runs.map(r => r.bench[p]).filter(Boolean); return all.length ? middle(all).toFixed(0) : '-' })
      console.log([row.file, mb(s.zip), mb(s.wasm), mb(s.gzip), mb(s.brotli), middle(row.runs.map(r => r.start)), ...speed].join(' | '))
    }
    if (full) for (const row of rows.filter(r => r.file !== full)) {
      const lacks = lacking(rows.find(r => r.file === full).runs[0].classes, row.runs[0].classes), beside = row.file.replace(/\.zip$/, '.json')
      console.log(`${path.basename(row.file)}: ${row.runs[0].classes.size} classes; ${lacks.gone.length} classes of the official template are gone, and ${lacks.members.length} members of classes that stayed`)
      if (write) fs.writeFileSync(beside, JSON.stringify({ ...JSON.parse(fs.readFileSync(beside)), ...lacks }, null, 1) + '\n')
    }
    return rows.some(r => r.runs.some(run => run.bad.length)) ? 1 : 0
  } finally { fs.rmSync(work, { recursive: true, force: true }) }
}
main(process.argv.slice(2)).then(code => process.exit(code), e => { console.error('stop: ' + e.message); process.exit(1) })

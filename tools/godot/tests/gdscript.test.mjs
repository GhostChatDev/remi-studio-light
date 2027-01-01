// Our own small reader of GDScript: words, classes, functions, where a local name ends. Beside Godot's own list of members it must say the same.
import assert from 'node:assert/strict';
import { join } from 'node:path';
import test from 'node:test';
import { PROJECT, STUDIO, cli, folder, inStudio, read as text } from './helper.mjs';
import { walk } from '../lib/files.mjs';
import { locals, read, tokens } from '../lib/gdscript.mjs';
import { godot, imported } from '../lib/godot.mjs';

const HERO = `@tool
@icon("res://icon.svg")
class_name Hero extends "res://base.gd"
## Runs and jumps.
## More.

signal hit(by: Node, much: int)      # a note: var nothing
enum Mode {IDLE, RUN = 5}
enum { LOOSE }
const SIZE := Vector2(3, 4)
@export_range(0, 10, 0.1) var speed: float = 3.0
@onready var body: Sprite2D = $Body/Speed
static var count: Dictionary[String, int] = {
	"a": 1,
}
var life: int = 3:
	set(value):
		life = value
	get:
		return life
var plain


## Goes one way.
func run(dir: float, much := 2, near: Array[Node2D] = [null], ...rest) -> void:
	var speed = dir * 2        # hides the one above
	if speed > 1:
		var part := "func fake(): var no"
		print(part, """
func also_fake():
""")
	for part in 3: print(part)
	near.map(func(one: Node2D) -> void:
		var inner := make(one)
		inner.hide())
	near.sort_custom(func(a, b): return f(a) < g(b)); print(near.any(func(c): return f(c)), near)
	match dir:
		var other: print(other)

static func make() -> Hero: return Hero.new()

@abstract func empty()


class Part extends Resource:
	var speed := 1
	func run(): pass
	class Deep:
		var x
class Tiny: var y := 1
`;

test('words: strings, comments, nodes and names are told apart, and nothing is lost', () => {
  const source = 'var a = r"\\d" + \'it"s\' + """x\n"y" """ # not "this"\nvar b = &"run" % 3 + %Unique.x + $"A B"/c.d ^"p:q" 0x1F 1_000.5e-3, .5 ünï\nif a: \\\n\tb >>= 1\n';
  const all = tokens(source);
  assert.deepEqual(all.filter((t) => t.t === 'str').map((t) => t.s), ['\\d', 'it"s', 'x\n"y" ', 'run', 'p:q']);
  assert.deepEqual(all.filter((t) => t.t === 'node').map((t) => t.v), ['%Unique', '$"A B"/c']);
  assert.deepEqual(all.filter((t) => t.t === 'note').map((t) => t.v), ['# not "this"']);
  assert.deepEqual(all.filter((t) => t.t === 'num').map((t) => t.v), ['3', '0x1F', '1_000.5e-3', '.5', '1']);
  assert.ok(all.some((t) => t.t === 'id' && t.v === 'ünï') && all.some((t) => t.v === '>>='));
  assert.deepEqual(all.filter((t) => t.first).map((t) => t.line), [1, 3, 4], 'a line that goes on is no new one');
  let at = 0;
  for (const t of all) { assert.match(source.slice(at, t.at), /^[\s\\]*$/); at = t.at + t.v.length; assert.equal(source.slice(t.at, at), t.v); }
});

test('classes and members, with types and lines', () => {
  const { top } = read(HERO);
  assert.deepEqual([top.name, top.up, top.says], ['Hero', '"res://base.gd"', 'Runs and jumps.']);
  assert.deepEqual(top.members.map((m) => `${m.line} ${m.sig}`), [
    '7 signal hit(by: Node, much: int)', '8 enum Mode {IDLE, RUN = 5}', '9 enum {LOOSE}', '10 const SIZE := Vector2(3, 4)', '11 @export_range(0, 10, 0.1) var speed: float = 3.0',
    '12 @onready var body: Sprite2D = $Body/Speed', '13 static var count: Dictionary[String, int] = {...}', '16 var life: int = 3', '21 var plain',
    '25 func run(dir: float, much := 2, near: Array[Node2D] = [null], ...rest) -> void', '40 static func make() -> Hero', '42 @abstract func empty()',
  ]);
  const says = (name) => top.members.find((m) => m.name === name).says;
  assert.deepEqual([says('run'), says('hit'), says('Mode')], ['Goes one way.', 'a note: var nothing', ''], 'the note above, or the one beside');
  assert.deepEqual(top.inner.map((c) => [c.name, c.up, c.line, c.members.map((m) => m.name), c.inner.map((d) => d.name)]), [['Part', 'Resource', 45, ['speed', 'run'], ['Deep']], ['Tiny', '', 50, ['y'], []]]);
});

test('a value goes to its end, also behind brackets', () => {
  const all = (text) => { const script = read(text); return script.top.members.map((m) => script.tokens.slice(...m.init).map((t) => t.v).join('')); };
  assert.deepEqual(all('var a := Hero.new().with(1, 2)\nvar b: Array[int] = [1, (2)]\nvar c = f(1):\n\tget: return c\nconst D = {a = 1}\n'), ['Hero.new().with(1,2)', '[1,(2)]', 'f(1)', '{a=1}']);
});

test('a local name counts from its declaration to the end of its block', () => {
  const script = read(HERO);
  const run = script.top.members.find((m) => m.name === 'run');
  const line = (i) => script.tokens[Math.min(i, script.tokens.length - 1)].line;
  assert.deepEqual(locals(script, run).map((l) => [l.name, line(l.from), line(l.to - 1)]), [
    ['dir', 25, 38], ['much', 25, 38], ['near', 25, 38], ['rest', 25, 38], ['speed', 26, 38], ['part', 28, 31], ['part', 32, 32], ['one', 33, 35], ['inner', 34, 35], ['a', 36, 36], ['b', 36, 36], ['c', 36, 36], ['other', 38, 38],
  ]);
  const lambda = locals(script, run).filter((l) => ['a', 'c'].includes(l.name)).map((l) => script.text.slice(script.tokens[l.from].at, script.tokens[l.to].at));
  assert.deepEqual(lambda, ['a, b): return f(a) < g(b)', 'c): return f(c)'], 'a lambda ends with its bracket or its comma');
  const life = script.top.members.find((m) => m.name === 'life');
  assert.deepEqual(locals(script, life).map((l) => [l.name, line(l.from), line(l.to - 1)]), [['value', 17, 18]]);
});

const only = { skip: !inStudio && 'the studio is not here' };
test('beside Godot: the same members in every script of the example games', only, async (t) => {
  const project = folder({ 'project.godot': PROJECT, 'tell.gd': 'extends SceneTree\n\n\nfunc _initialize() -> void:\n\tfor file in DirAccess.get_files_at("res://all"):\n\t\tif not file.ends_with(".gd"):\n\t\t\tcontinue\n\t\tvar s: GDScript = load("res://all/" + file)\n\t\tvar own := []\n\t\tfor m in s.get_script_method_list() + s.get_script_signal_list():\n\t\t\town.append(m.name)\n\t\tfor m in s.get_script_property_list():\n\t\t\tif m.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:\n\t\t\t\town.append(m.name)\n\t\tfor c: String in s.get_script_constant_map():\n\t\t\town.append(c)\n\t\tprint("GOT ", file, " ", ",".join(own))\n\tquit()\n' });
  const kit = join(STUDIO, 'proof', 'arcade', 'kit');
  const { cpSync } = await import('node:fs');
  const files = walk(kit).filter((f) => f.endsWith('.gd') && !f.includes('/tests/') && /^extends (RefCounted|Node\w*|Resource|Control)$/m.test(text(kit, f)) && !/^#|@tool/.test(text(kit, f)));
  files.forEach((f) => cpSync(join(kit, f), join(project, 'all', f.split('/').at(-1))));
  await imported(project);
  const said = await godot(['-s', 'tell.gd'], { project });
  let same = 0;
  for (const [, file, list] of said.out.matchAll(/^GOT (\S+) (.*)$/gm)) {
    const { top } = read(text(project, 'all', file));
    const ours = [...top.members.filter((m) => !(m.kind === 'var' && m.static)).flatMap((m) => (m.kind === 'enum' ? [m.name, ...(m.name ? [] : m.values)] : [m.name])), ...top.inner.map((c) => c.name)].filter(Boolean);
    const theirs = new Set(list.split(',').filter((n) => n && !n.startsWith('@')));
    if (!theirs.size) continue;                                       // it needs a class that is not there; static variables are not in Godot's list
    assert.deepEqual([...new Set(ours)].sort(), [...theirs].sort(), file);
    same++;
  }
  t.diagnostic(`${same} scripts of ${files.length}`);
  assert.ok(same > 20, `${same} compared\n${said.text.slice(0, 500)}`);
});

test('outline: a script as a short list with lines', () => {
  const project = folder({ 'project.godot': PROJECT, 'game/hero.gd': HERO });
  const got = cli(['script', 'outline', 'game/hero.gd'], { cwd: project });
  assert.equal(got.code, 0, got.text + got.err);
  assert.match(got.text, /^game\/hero\.gd {2}class Hero extends "res:\/\/base\.gd" {2}\(\d+ lines\)\nRuns and jumps\.\n/);
  assert.match(got.text, /\n {4}25 {2}func run\(.*\) -> void {3}## Goes one way\.\n/);
  assert.match(got.text, /\n {4}45 {2}class Part extends Resource\n {4}46 {4}var speed := 1\n/);
  const wrong = cli(['script', 'outline', 'game/hreo.gd'], { cwd: project });
  assert.deepEqual([wrong.code, /Did you mean "game\/hero\.gd"/.test(wrong.text)], [2, true]);
});

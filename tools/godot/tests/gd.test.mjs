// The parts that the jobs in gd/ are built from: each compiles alone, scenes go through the text reader to the letter, values get the right type.
import assert from 'node:assert/strict';
import { readdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, STUDIO, folder, inStudio } from './helper.mjs';
import { walk } from '../lib/files.mjs';
import { job } from '../lib/godot.mjs';

const GD = join(HERE, 'gd').replaceAll('\\', '/');
/** Runs a job that is written here: `body` is the inside of work(data). */
const ask = async (body, data = {}, base = 'job.gd', more = '') => (await job(join(folder({ 'go.gd': `extends "${GD}/${base}"\n${more}\nfunc work(data: Dictionary) -> Variant:\n${body.replace(/^/gm, '\t')}\n` }), 'go.gd'), data)).value;

test('every file compiles', async () => {
  const files = readdirSync(GD).filter((f) => f.endsWith('.gd')).map((f) => `${GD}/${f}`);
  assert.deepEqual(await ask('return data.files.filter(func(f: String) -> bool: return (load(f) as GDScript).get_instance_base_type() == &"")', { files }), []);
});

test('every scene and resource goes through the text reader and back to the letter', { skip: !inStudio && 'the scenes lie in the studio' }, async () => {
  const files = walk(STUDIO, { ignored: true }).filter((f) => /\.(tscn|tres)$/.test(f)).map((f) => join(STUDIO, f));
  assert.ok(files.length > 5);
  assert.deepEqual(await ask(`var bad := []
for path: String in data.files:
	var text := FileAccess.get_file_as_string(path)
	var doc: GtDoc = GtDoc.of(text)
	doc.tidy()
	if doc.text() != text: bad.append(path + " " + doc.wrong)
	for s in doc.sections: s.head = ""
	if doc.text() != text: bad.append(path + ": a first line is written another way")
return bad`, { files }, 'job.gd', `const GtDoc := preload("${GD}/doc.gd")`), []);
});

test('the text reader: values over many lines, texts with brackets and quotes, comments, new and removed parts', async () => {
  const text = `; top
[gd_scene format=3 uid="uid://a"]

[ext_resource type="Script" path="res://a.gd" id="1_a"]
[ext_resource type="Script" path="res://b.gd" id="2_b"]

; ours
[node name="A ] \\" b" type="Node" groups=["x y", "z"]]
script = ExtResource("1_a")
bag = {
"a": [1, 2],
"b [": "text \\\\"
}
"my own" = "two
[node] lines"
; last

[connection signal="s" from="." to="." method="m" binds= [1, "a b"]]
`;
  const got = await ask(`var doc: GtDoc = GtDoc.of(data.text)
var node: GtDoc.GtSection = doc.all("node")[0]
var out := {"same": doc.text() == data.text, "name": node.word("name"), "groups": node.words.groups, "own": node.value("my own"), "bag": str_to_var(node.value("bag"))["b ["], "binds": doc.all("connection")[0].words.binds, "wrong": doc.wrong}
var used := doc.used()
node.put("bag", "3")
node.drop("script")
doc.fresh("connection", {"signal": "\\"t\\""})
doc.fresh("sub_resource", {"type": "\\"X\\"", "id": "\\"x\\""})
doc.sweep(used, ["1_a", "2_b", "x"])
doc.tidy()
out.after = doc.text()
out.broken = [GtDoc.of("hello").wrong, GtDoc.of("[gd_scene]\\nwhat is this\\n").wrong]
return out`, { text }, 'job.gd', `const GtDoc := preload("${GD}/doc.gd")`);
  assert.deepEqual({ ...got, after: '', broken: '' }, { same: true, name: 'A ] " b', groups: '["x y", "z"]', own: '"two\n[node] lines"', bag: 'text \\', binds: '[1, "a b"]', wrong: '', after: '', broken: '' });
  assert.equal(got.after, text.replace('[ext_resource type="Script" path="res://a.gd" id="1_a"]\n', '').replace('script = ExtResource("1_a")\n', '').replace(/bag = \{[^}]*\}/, 'bag = 3')
    .replace('; ours\n', '[sub_resource type="X" id="x"]\n\n; ours\n') + '[connection signal="t"]\n', 'a resource that nobody used before stays, one that lost its user goes');
  assert.match(got.broken[0], /line 1 can not be read: hello/);
  assert.match(got.broken[1], /line 2 can not be read: what is this/);
});

test('a value gets the type of its property, and a path the way from its node', async () => {
  const got = await ask(`var fit := GtFit.new()
var out := []
for row: Array in data.rows:
	var value: Variant = fit.value(row[0], {"type": int(row[1]), "hint": int(row[2]), "hint_string": row[3]})
	out.append(var_to_str(value) if fit.wrong == "" else fit.wrong)
return out + [GtLike.near("Hreo", ["Room", "Hero", "Foe/Hero"])]`, { rows: [
    [3, 2, 0, ''], [3, 3, 0, ''], [2.5, 2, 0, ''], [[1, 2], 5, 0, ''], [[1, 2, 3], 6, 0, ''], ['#ff0000', 20, 0, ''], ['iron', 2, 2, 'Wood:3,Iron:7'], [['b'], 2, 6, 'a,b,c'], [['a', 1], 28, 23, '4:'], [{ x: 1 }, 27, 23, '21:;2:'],
  ] }, 'job.gd', `const GtFit := preload("${GD}/fit.gd")\nconst GtLike := preload("${GD}/like.gd")`);
  assert.deepEqual(got, ['3', '3.0', '2.5 does not fit; it is int, like 3', 'Vector2(1, 2)', '[1,2,3] does not fit; it is Vector2i, like [1, 2]', 'Color(1, 0, 0, 1)', '7', '2', '["a", "1"]', '{\n&"x": 1\n}', ['Hero', 'Foe/Hero']]);
});

test('paths of nodes, and what happens to them when a node moves', async () => {
  const text = `[gd_scene format=3]

[node name="Top" type="Node2D"]

[node name="A" type="Node2D" parent="."]
near = NodePath("../B/C:position")
self = NodePath("%C/D")

[node name="B" type="Node2D" parent="."]

[node name="C" type="Node2D" parent="B"]
unique_name_in_owner = true

[node name="D" type="Node2D" parent="B/C"]
up = NodePath("../../../A")
`;
  const got = await ask(`var doc: GtDoc = GtDoc.of(data.text)
var tree := GtNodes.new("", false)
tree.read(doc)
var out := [GtNodes.way("B/C", "A"), GtNodes.way("A", "A"), tree.follow("A", "../B/C"), tree.follow("A", "%C/D:x"), tree.follow("A", "../../B"), tree.find("Top/B").path, GtMoves.pointing(doc, tree, "B")]
GtMoves.follow(doc, tree, "B/C", "E")
return out + [doc.text()]`, { text }, 'job.gd', `const GtDoc := preload("${GD}/doc.gd")\nconst GtNodes := preload("${GD}/nodes.gd")\nconst GtMoves := preload("${GD}/moves.gd")`);
  assert.deepEqual(got.slice(0, 7), ['../../A', '.', 'B/C', 'B/C/D', '', 'B', ['A: near', 'A: self']]);
  assert.equal(got[7], text.replace('"../B/C:position"', '"../E:position"').replace('"%C/D"', '"%E/D"').replace('"../../../A"', '"../../A"'));
});

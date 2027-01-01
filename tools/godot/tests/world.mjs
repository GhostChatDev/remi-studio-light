// A small game for the tests of scenes, resources, animations, tiles and assets, and a way to ask Godot what it sees in it.
//   const w = await world({ 'more.gd': '...' })       a new project; every call has its own. { fresh: true }: import them too
//   await w.good('scene', 'edit', { ... })            the text of the answer; the test fails when it is red
//   await w.no(1, /words/, 'scene', 'edit', {...})    refused with this code and these words
//   await w.godot('return load("res://a.tscn")...')   the body of a function, run in Godot; its value comes back as JSON
import assert from 'node:assert/strict';
import { cpSync } from 'node:fs';
import { join } from 'node:path';
import { deflateSync } from 'node:zlib';
import { folder, put, read } from './helper.mjs';
import { call } from '../lib/call.mjs';
import { godot, imported, wasImported } from '../lib/godot.mjs';
import { load } from '../lib/registry.mjs';

const tools = await load();

const crc = (bytes) => { let c = -1; for (const b of bytes) { c ^= b; for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (c & 1 ? 0xedb88320 : 0); } return ~c >>> 0; };
/** A picture: colour(x, y) gives [r, g, b, a]. */
export function png(width, height, colour) {
  const rows = Buffer.alloc((width * 4 + 1) * height);
  for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) rows.set(colour(x, y), y * (width * 4 + 1) + 1 + x * 4);
  const part = (name, data) => { const body = Buffer.concat([Buffer.from(name), data]); const out = Buffer.alloc(body.length + 8); out.writeUInt32BE(data.length, 0); body.copy(out, 4); out.writeUInt32BE(crc(body), body.length + 4); return out; };
  const head = Buffer.alloc(13); head.writeUInt32BE(width, 0); head.writeUInt32BE(height, 4); head.set([8, 6, 0, 0, 0], 8);
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), part('IHDR', head), part('IDAT', deflateSync(rows)), part('IEND', Buffer.alloc(0))]);
}

/** A sound: wave(seconds) gives -1 to 1. */
export function wav(seconds, wave, rate = 22050) {
  const n = Math.round(seconds * rate), out = Buffer.alloc(44 + n * 2);
  out.write('RIFF', 0); out.writeUInt32LE(36 + n * 2, 4); out.write('WAVEfmt ', 8); out.writeUInt32LE(16, 16); out.writeUInt16LE(1, 20); out.writeUInt16LE(1, 22);
  out.writeUInt32LE(rate, 24); out.writeUInt32LE(rate * 2, 28); out.writeUInt16LE(2, 32); out.writeUInt16LE(16, 34); out.write('data', 36); out.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) out.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(wave(i / rate) * 32767))), 44 + i * 2);
  return out;
}

const FILES = {
  'project.godot': `config_version=5

[application]

config/name="Small world"

[autoload]

Game="*res://game.gd"

[layer_names]

2d_physics/layer_1="world"
2d_physics/layer_3="foes"
`,
  // The autoload and the hero leave a trace when their code runs: no tool that only edits may do that.
  'game.gd': 'extends Node\nfunc _ready() -> void:\n\tFileAccess.open("res://ran.txt", FileAccess.WRITE).store_string("game")\n',
  'hero.gd': `class_name Hero
extends CharacterBody2D
signal hurt(by: Node2D, much: int)
enum Kind { WOOD, IRON }
@export var speed: float = 90.0
@export var kind: Kind = Kind.WOOD
@export var goal: Node2D
@export var friends: Array[Node2D] = []
@export var way: NodePath
@export var arms: Array[Weapon] = []
@export var bag: Dictionary[StringName, int] = {}
@export var words: String = ""
var secret: int = 3
func _init() -> void:
	FileAccess.open("res://ran.txt", FileAccess.WRITE).store_string("hero")
func on_hit(_body: Node2D) -> void:
	pass
func on_more(_body: Node2D, _much: int, _word: String = "") -> void:
	pass
func body() -> Node:
	return $Body
`,
  'weapon.gd': 'class_name Weapon\nextends Resource\n@export var damage: int = 1\n@export var pic: Texture2D\n',
  'hero.tscn': `[gd_scene format=3 uid="uid://chero0000001"]

[ext_resource type="Script" path="res://hero.gd" id="1_hero"]
[ext_resource type="Texture2D" path="res://sheet.png" id="2_shee"]

[sub_resource type="CircleShape2D" id="CircleShape2D_a1"]
radius = 6.0

; the body is drawn from its feet
[sub_resource type="Animation" id="Animation_walk"]
length = 0.4
tracks/0/type = "value"
tracks/0/imported = false
tracks/0/enabled = true
tracks/0/path = NodePath("Body:position")
tracks/0/interp = 1
tracks/0/loop_wrap = true
tracks/0/keys = {
"times": PackedFloat32Array(0, 0.2),
"transitions": PackedFloat32Array(1, 1),
"update": 0,
"values": [Vector2(0, -8), Vector2(0, -9)]
}

[sub_resource type="AnimationLibrary" id="AnimationLibrary_a"]
_data = {
&"walk": SubResource("Animation_walk")
}

[node name="Hero" type="CharacterBody2D" unique_id=11 node_paths=PackedStringArray("goal") groups=["heroes"]]
collision_layer = 2
script = ExtResource("1_hero")
speed = 120.0
goal = NodePath("Body")
way = NodePath("Body")

[node name="Body" type="Sprite2D" parent="." unique_id=12]
position = Vector2(0, -8)
texture = ExtResource("2_shee")
hframes = 2

[node name="Shape" type="CollisionShape2D" parent="." unique_id=13]
unique_name_in_owner = true
shape = SubResource("CircleShape2D_a1")

[node name="Zone" type="Area2D" parent="." unique_id=14]

[node name="Edge" type="CollisionShape2D" parent="Zone" unique_id=15]
shape = SubResource("CircleShape2D_a1")

[node name="Moves" type="AnimationPlayer" parent="." unique_id=16]
libraries/ = SubResource("AnimationLibrary_a")

[connection signal="body_entered" from="Zone" to="." method="on_hit"]
`,
  'room.tscn': `[gd_scene format=3 uid="uid://croom0000001"]

[ext_resource type="PackedScene" path="res://hero.tscn" id="1_hero"]

[node name="Room" type="Node2D" unique_id=21]

[node name="Hero" parent="." unique_id=22 instance=ExtResource("1_hero")]
position = Vector2(40, 80)

[node name="Body" parent="Hero" index="0" unique_id=12]
modulate = Color(1, 0, 0, 1)

[node name="Lamp" type="PointLight2D" parent="." unique_id=23]

[editable path="Hero"]
`,
  'sheet.png': png(32, 16, (x, y) => (x < 16 ? [200, 40, 40, 255] : (y + x) % 2 ? [40, 200, 40, 255] : [0, 0, 0, 0])),
};

let first;                                  // one import for a whole test file; every world is a copy of it
export async function world(more = {}, { fresh = false } = {}) {
  first ??= (async () => { const root = folder(FILES); await imported(root); return root; })();
  const root = folder();
  cpSync(await first, root, { recursive: true });
  for (const [path, text] of Object.entries(more)) put(join(root, path), text);
  if (fresh) await imported(root); else wasImported(root);          // an import takes seconds, and most of these files need none
  const ask = (tool, op, args = {}) => call(tools, tool, { op, ...args }, { cwd: root });
  return {
    root, ask,
    read: (path) => read(root, path),
    good: async (tool, op, args) => { const r = await ask(tool, op, args); assert.equal(r.code, 0, r.text); return r.text; },
    no: async (code, says, tool, op, args) => { const r = await ask(tool, op, args); assert.equal(r.code, code, r.text); assert.match(r.text, says); return r.text; },
    godot: async (body) => {
      const file = join(folder({ 'ask.gd': `extends SceneTree\nfunc _initialize() -> void:\n\tprint("GOT ", JSON.stringify(ask()))\n\tquit()\nfunc ask() -> Variant:\n${body.replace(/^/gm, '\t')}\n` }), 'ask.gd');
      const said = await godot(['-s', file], { project: root });
      const got = /^GOT (.*)$/m.exec(said.out)?.[1];
      assert.ok(got, said.text);
      assert.deepEqual(said.errors.filter((e) => /SCRIPT|Parse/.test(e.text) || e.file.startsWith('res://')), [], said.text);
      return JSON.parse(got);
    },
  };
}

/** The lines that differ: { out: [...], in: [...] }. */
export function changed(before, after) {
  const a = before.split('\n'), b = after.split('\n');
  const rest = [...b];
  const out = a.filter((line) => { const i = rest.indexOf(line); if (i >= 0) rest.splice(i, 1); return i < 0; });
  return { out, in: rest };
}

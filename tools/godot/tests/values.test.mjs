// A value from JSON becomes the line that Godot would write, or a sentence that says what would fit.
import assert from 'node:assert/strict';
import { join } from 'node:path';
import test from 'node:test';
import { HERE, folder } from './helper.mjs';
import { job } from '../lib/godot.mjs';

const GD = join(HERE, 'gd').replaceAll('\\', '/');
const ask = async (rows) => (await job(join(folder({ 'go.gd': `extends "${GD}/inside.gd"
const GtDoc := preload("${GD}/doc.gd")
const GtThings := preload("${GD}/things.gd")
func work(data: Dictionary) -> Variant:
	var out := []
	for row: Array in data.rows:
		var doc: GtDoc = GtDoc.of("[gd_scene format=3]\\n")
		var things := GtThings.new(doc, ears)
		var thing := things.make(row[0], "Node")
		var lines := things.change_all(thing, row[1])
		doc.tidy()
		out.append(things.wrong if things.wrong != "" else {"lines": lines, "more": doc.text().split("\\n", true, 2)[-1]})
		things.free_all()
	return out
` }), 'go.gd'), { rows })).value;

test('every kind of value', async () => {
  const good = [
    ['Node2D', { position: [1, 2.5] }, { position: 'Vector2(1, 2.5)' }],
    ['Node2D', { position: 'Vector2(1, 2)', z_index: '3', visible: 0 }, { position: 'Vector2(1, 2)', z_index: '3', visible: 'false' }],
    ['Node2D', { position: { x: 4, y: 5 } }, { position: 'Vector2(4, 5)' }],
    ['Node2D', { 'position:y': 7 }, { position: 'Vector2(0, 7)' }],
    ['Node2D', { rotation_degrees: 180 }, { rotation: '3.1415927' }],
    ['Node2D', { modulate: 'cornflowerblue' }, { modulate: 'Color(0.39215687, 0.58431375, 0.92941177, 1)' }],
    ['Node2D', { modulate: [1, 0.5, 0] }, { modulate: 'Color(1, 0.5, 0, 1)' }],
    ['Node2D', { texture_filter: 'nearest', process_mode: 'Always' }, { texture_filter: '1', process_mode: '3' }],
    ['Node2D', { 'metadata/note': ['a', 1, 1.5, 'Vector2(1, 2)'] }, { 'metadata/note': '["a", 1, 1.5, Vector2(1, 2)]' }],
    ['Area2D', { collision_mask: [1, 4], collision_layer: 6 }, { collision_mask: '9', collision_layer: '6' }],
    ['Control', { size_flags_horizontal: ['expand', 'fill'] }, { size_flags_horizontal: '3' }],
    ['Control', { size: [40, 20], position: [4, 4] }, { offset_left: '4.0', offset_top: '4.0', offset_right: '44.0', offset_bottom: '24.0' }],
    ['Sprite2D', { frame: 3, hframes: 4 }, { frame: '3', hframes: '4' }],
    ['Node3D', { position: [1, 2, 3], scale: [2, 2, 2] }, { transform: 'Transform3D(2, 0, 0, 0, 2, 0, 0, 0, 2, 1, 2, 3)' }],
    ['RemoteTransform2D', { remote_path: '../A' }, { remote_path: 'NodePath("../A")' }],
    ['Line2D', { points: [[0, 0], [8, 4]] }, { points: 'PackedVector2Array(0, 0, 8, 4)' }],
    ['Label', { text: 'a "b"\nc', horizontal_alignment: 'center', 'theme_override_font_sizes/font_size': 8 }, { text: '"a \\"b\\"\nc"', horizontal_alignment: '1', 'theme_override_font_sizes/font_size': '8' }],
  ];
  const said = await ask(good.map((g) => g.slice(0, 2)));
  good.forEach(([type, set, lines], i) => assert.deepEqual(said[i].lines ?? said[i], lines, `${type} ${JSON.stringify(set)}`));
});

test('new resources inside each other come before the one that uses them', async () => {
  const [got] = await ask([['MeshInstance3D', { mesh: { new: 'BoxMesh', size: [1, 2, 3], material: { new: 'ShaderMaterial', shader: { new: 'Shader', code: 'shader_type spatial;\nuniform float glow = 1.0;' }, 'shader_parameter/glow': 0.5 } } }]]);
  assert.match(got.more ?? got, /^\[sub_resource type="Shader" id="(Shader_\w+)"\]\ncode = "shader_type spatial;\nuniform float glow = 1\.0;"\n\n\[sub_resource type="ShaderMaterial" id="(ShaderMaterial_\w+)"\]\nrender_priority = 0\nshader = SubResource\("\1"\)\nshader_parameter\/glow = 0\.5\n\n\[sub_resource type="BoxMesh" id="\w+"\]\nmaterial = SubResource\("\2"\)\nsize = Vector3\(1, 2, 3\)\n$/);
});

test('what does not fit is said with the name, the type and what is like it', async () => {
  const bad = [
    ['Node2D', { position: 5 }, /^position: 5 does not fit; it is Vector2, like \[1, 2\]$/],
    ['Node2D', { positon: [1, 2] }, /^Node2D has no "positon"\. Like it: position/],
    ['Node2D', { modulate: [255, 0, 0] }, /parts of a colour go from 0 to 1, or say "#ff8800"/],
    ['Node2D', { texture_filter: 'sharp' }, /texture_filter: "sharp" does not fit; it is int, one of: Inherit, Nearest, Linear/],
    ['Node2D', { global_position: [1, 2] }, /global_position is only known in a running game; set position/],
    ['Node2D', { z_index: 1.5 }, /z_index: 1\.5 does not fit; it is int/],
    ['Node2D', { 'position:z': 1 }, /has no "position:z"; it has position:x, position:y/],
    ['Area2D', { collision_mask: ['world'] }, /no layer has a name yet\. Say its number, 1 to 32, or name it: project op=set name=layer_names\/2d_physics\/layer_1/],
    ['Area2D', { collision_mask: [40] }, /no layer 40/],
    ['Control', { size_flags_horizontal: ['grow'] }, /there is no flag "grow"; there is: Fill, Expand/],
    ['Sprite2D', { texture: 'res://no.png' }, /texture: there is no file res:\/\/no\.png/],
    ['Sprite2D', { texture: 5 }, /texture: 5 does not fit; it is Texture2D: a file "res:\/\/\.\.\." or a new one/],
    ['CollisionShape2D', { shape: { new: 'CircleShape2D', radus: 5 } }, /shape: \{"new": "CircleShape2D"\}: CircleShape2D has no "radus"\. Like it: radius/],
    ['CollisionShape2D', { shape: { new: 'Shape2D' } }, /Shape2D can not be made itself; one of: .*CircleShape2D/],
    ['CollisionShape2D', { shape: { new: 'Node2D' } }, /Node2D is no resource/],
    ['Sprite2D', { frame: 4, hframes: 2 }, /^Godot does not take frame = 4: Index p_frame = 4 is out of bounds/],
    ['Line2D', { points: [[0, 0], [8]] }, /points: \[8\] does not fit; it is Vector2/],
  ];
  const said = await ask(bad.map((b) => b.slice(0, 2)));
  bad.forEach(([type, set, words], i) => assert.match(typeof said[i] === 'string' ? said[i] : `taken: ${JSON.stringify(said[i])}`, words, `${type} ${JSON.stringify(set)}`));
});

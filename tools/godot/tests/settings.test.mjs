// project.godot is changed line by line: what was not named stays as it is.
import assert from 'node:assert/strict';
import test from 'node:test';
import { FILE, folder } from './helper.mjs';
import { edit } from '../lib/settings.mjs';
import { fileOf } from '../lib/uids.mjs';

test('one line changes and every other stays', () => {
  const diff = (changes) => { const a = FILE.split('\n'), b = edit(FILE, changes).split('\n'); return [a.filter((l) => !b.includes(l)), b.filter((l) => !a.includes(l))]; };
  assert.deepEqual(diff({ 'display/window/size/viewport_width': '640' }), [['window/size/viewport_width=1280'], ['window/size/viewport_width=640']]);
  assert.deepEqual(diff({ 'display/window/size/viewport_height': '720' }), [[], ['window/size/viewport_height=720']]);
  assert.deepEqual(diff({ 'input/left hand': null }), [['[input]', '"left hand"={', '"deadzone": 0.5,', '"events": []', '}'], []]);
  assert.deepEqual(diff({ 'application/config/description': '"one"' }), [['config/description="two', 'lines = here"'], ['config/description="one"']]);
  assert.equal(edit(edit(FILE, { 'zoo/a': '1', 'autoload/B': '"x"' }), { 'zoo/a': null, 'autoload/B': null }), FILE, 'there and back leaves no trace');
  assert.deepEqual(diff({ 'nothing/there': null }), [[], []]);
  assert.match(edit(FILE, { 'layer_names/2d_physics/layer_1': '"wall"' }), /}\n\n\[layer_names\]\n\n2d_physics\/layer_1="wall"\n\n\[rendering\]/, 'a new section comes at its place');
  assert.match(edit(FILE, { 'zoo/a': '1' }), /gl_compatibility"\n\n\[zoo\]\n\na=1\n$/);
  assert.match(edit(FILE, { 'input/grab it': '{}' }), /}\n"grab it"=\{\}\n\n\[rendering\]/);
  assert.equal(edit(FILE.replaceAll('\n', '\r\n'), { 'display/window/size/viewport_width': '640' }).replaceAll('\r\n', '').includes('\n'), false, 'the line ends stay');
});

test('a uid leads to its file: scene, resource, script, picture', () => {
  const project = folder({ 'a.tscn': '[gd_scene format=3 uid="uid://a1"]\n', 'b.gd': '', 'b.gd.uid': 'uid://b1\n', 'c.png': '', 'c.png.import': '[remap]\n\nimporter="texture"\nuid="uid://c1"\n' });
  assert.deepEqual(['uid://a1', '*uid://b1', 'uid://c1', 'res://b.gd', 'b.gd', 'uid://x', 'res://gone.gd', ''].map((n) => fileOf(project, n)), ['a.tscn', 'b.gd', 'c.png', 'b.gd', 'b.gd', '', '', '']);
});

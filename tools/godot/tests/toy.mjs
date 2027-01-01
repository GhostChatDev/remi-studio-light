// A small game for the tests of `game` and `look`. Everything that can go wrong in a running game can be asked of it.
import { cpSync, existsSync, readdirSync, readlinkSync } from 'node:fs';
import { join } from 'node:path';
import { folder, put, running } from './helper.mjs';
import { imported, wasImported } from '../lib/godot.mjs';

const HERO = `class_name ToyHero
extends CharacterBody2D
signal hurt(by: int)
var hp: int = 10
var seen: Array = []
var bag: Dictionary = {"coins": 3, "keys": [1, 2]}
var _own: int = 0
func _physics_process(_delta: float) -> void:
	velocity.x = Input.get_axis("go_left", "go_right") * 173.0
	velocity.y += 21.7
	move_and_slide()
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -411.3
		seen.append(["jump", Engine.get_physics_frames() - Save.first])
	if randf() < 0.5:
		position.x += randf() * 0.01
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		seen.append(["jump in _process", Engine.get_physics_frames() - Save.first])
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		seen.append(["moved", event.position, event.relative])
	elif event.is_pressed() and not event is InputEventScreenTouch and not event is InputEventAction:
		seen.append([event.get_class(), event.as_text()])
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		seen.append([event.get_class(), event.index, event.position])
func take_hit(damage: int, from: Node2D = null) -> int:
	hp -= damage
	hurt.emit(damage)
	return hp if from == null else -1
func bad() -> void:
	var nobody: Node = null
	deeper(nobody)
func deeper(who: Node) -> void:
	who.get_parent()
`;

const MAIN = `extends Node2D
var clicked: Array = []
func _ready() -> void:
	for x in 2:
		var foe := Node2D.new()
		foe.set_script(load("res://foe.gd"))
		foe.position = Vector2(200 + x * 30, 90)
		add_child(foe)
func _physics_process(_delta: float) -> void:
	match Save.wish:
		"quit": get_tree().quit()
		"quit 3": get_tree().quit(3)
		"loop":
			while Save.wish == "loop":
				pass
		"crash": OS.crash("asked for")
		"errors": push_error("the lamp is out")
		"other": get_tree().change_scene_to_file("res://other.tscn")
func _on_start() -> void: clicked.append("Start")
func _on_covered() -> void: clicked.append("Covered")
func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("#203040"))
	draw_rect(Rect2(280, 150, 20, 10), Color.RED)
`;

const SCENE = `[gd_scene format=3]

[ext_resource type="Script" path="res://main.gd" id="1"]
[ext_resource type="Script" path="res://hero.gd" id="2"]

[sub_resource type="RectangleShape2D" id="body"]
size = Vector2(12, 20)

[sub_resource type="WorldBoundaryShape2D" id="ground"]

[node name="Main" type="Node2D"]
script = ExtResource("1")

[node name="Hero" type="CharacterBody2D" parent="." groups=["people"]]
position = Vector2(60, 100)
script = ExtResource("2")

[node name="Shape" type="CollisionShape2D" parent="Hero"]
shape = SubResource("body")

[node name="Body" type="ColorRect" parent="Hero"]
offset_left = -6.0
offset_top = -10.0
offset_right = 6.0
offset_bottom = 10.0
mouse_filter = 2
color = Color(0, 1, 0, 1)

[node name="Ground" type="StaticBody2D" parent="."]
position = Vector2(0, 140)

[node name="Shape" type="CollisionShape2D" parent="Ground"]
shape = SubResource("ground")

[node name="Hud" type="CanvasLayer" parent="."]

[node name="Go" type="Button" parent="Hud"]
offset_left = 10.0
offset_top = 10.0
offset_right = 70.0
offset_bottom = 34.0
focus_mode = 0
text = "Start"

[node name="Under" type="Button" parent="Hud"]
offset_left = 100.0
offset_top = 10.0
offset_right = 170.0
offset_bottom = 34.0
focus_mode = 0
text = "Covered"

[node name="Over" type="Panel" parent="Hud"]
offset_left = 90.0
offset_top = 5.0
offset_right = 180.0
offset_bottom = 40.0

[node name="Off" type="Button" parent="Hud"]
offset_left = 200.0
offset_top = 10.0
offset_right = 260.0
offset_bottom = 34.0
disabled = true
text = "Later"

[node name="Name" type="LineEdit" parent="Hud"]
offset_left = 200.0
offset_top = 50.0
offset_right = 300.0
offset_bottom = 74.0
placeholder_text = "Your name"

[connection signal="pressed" from="Hud/Go" to="." method="_on_start"]
[connection signal="pressed" from="Hud/Under" to="." method="_on_covered"]
`;

const key = (code) => `{"deadzone": 0.5, "events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":${code},"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]}`;

export const project = (more = '') => `config_version=5

[application]

config/name="Toy"
run/main_scene="res://main.tscn"

[autoload]

Save="*res://save.gd"

[display]

window/size/viewport_width=320
window/size/viewport_height=180
window/size/window_width_override=960
window/size/window_height_override=600
window/stretch/mode="viewport"

[input]

go_left=${key(4194319)}
go_right=${key(4194321)}
jump=${key(32)}

[rendering]

renderer/rendering_method="gl_compatibility"
${more}`;

export const FILES = {
  'project.godot': project(),
  'main.tscn': SCENE, 'main.gd': MAIN, 'hero.gd': HERO,
  'foe.gd': 'extends Node2D\nvar hp: int = 4\nfunc _init() -> void:\n\tadd_to_group("foes")\n',
  'save.gd': 'extends Node\nvar wish: String = ""\nvar first: int = -1\nfunc _physics_process(_delta: float) -> void:\n\tif first < 0:\n\t\tfirst = Engine.get_physics_frames() - 1\n\t\tprint("up")\n',
  'other.tscn': '[gd_scene format=3]\n\n[node name="Other" type="Node2D"]\n',
};

let first;
/** A new copy, already imported: an import takes seconds, and one is enough for all. */
export async function toy(more = {}) {
  first ??= (async () => { const root = folder(FILES); await imported(root); return root; })();
  const root = folder();
  cpSync(await first, root, { recursive: true });
  for (const [path, text] of Object.entries(more)) put(join(root, path), text);
  wasImported(root);
  return root;
}

/** How many programs stand in this folder. The screen of our own (Xvfb) is one of them, and its command line does not say for whom it is. */
export const standing = (root) => (existsSync('/proc/self/cwd') ? readdirSync('/proc').filter((p) => { try { return /^\d+$/.test(p) && readlinkSync(`/proc/${p}/cwd`) === root; } catch { return false; } }) : running(root)).length;

// A small game in which one name, speed, means many things; for the tests of uses and rename.
import { PROJECT } from './helper.mjs';

export const files = {
  'project.godot': `${PROJECT}\n[autoload]\n\nGame="*res://game/state.gd"\n`,
  'game/state.gd': 'extends Node\n\nvar score: int = 0\nvar hero: Hero\n',
  'game/hero.gd': `class_name Hero
extends Node2D

signal hit(speed: float)
enum Mode {IDLE, RUN}
@export var speed: float = 3.0      # speed in px
var mode: Mode = Mode.IDLE
var foes: Array[Foe] = []


func run(dir: float) -> void:
	position.x += dir * speed
	speed = move_toward(speed, 0.0, 1.0)
	print("speed is", speed)
	var speed_up := speed * 2
	hit.emit(speed_up)
	for f in foes:
		f.speed = speed
		f.run(1.0)


func _process(_dt: float) -> void:
	mode = Mode.RUN


func _on_hit(_much: float) -> void:
	call("run", 1.0)
	create_tween().tween_property(self, "position:x", 3, 1)
	create_tween().tween_property(self, "speed", 3, 1)
`,
  'game/big_hero.gd': 'class_name BigHero\nextends Hero\n\n\nfunc run(dir: float) -> void:\n\tsuper(dir)\n\tself.speed += 1\n\tvar pace := 3\n\tprint(pace, speed)\n',
  'game/foe.gd': 'class_name Foe\nextends Node2D\n\nvar speed := 1.0\n\n\nfunc run(_dir: float) -> void:\n\tspeed += 1\n\tvar data := {speed = 3}; var more := {"speed": speed}\n\tprint(data.speed, more)\n',
  'game/room.gd': 'extends Node2D\n\nconst HeroKind := preload("hero.gd")\n\n\nfunc _ready() -> void:\n\tvar h := Hero.new()\n\th.speed = 2\n\t($Hero as Hero).speed = 4\n\tGame.hero.speed = 5\n\tvar who = $Hero\n\twho.speed = 6\n\tvar k: HeroKind = null\n\tif k:\n\t\tk.speed = 7\n\tfor speed in 3:\n\t\tprint(speed)\n\tHero.new().run(1)\n\tprint(_one().speed)\n\n\nfunc _one() -> BigHero:\n\treturn null\n',
  'game/room.tscn': `[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://game/room.gd" id="1"]
[ext_resource type="Script" path="res://game/hero.gd" id="2"]
[ext_resource type="Script" path="res://game/foe.gd" id="3"]

[node name="Room" type="Node2D"]
script = ExtResource("1")

[node name="Hero" type="Node2D" parent="."]
script = ExtResource("2")
speed = 9.0

[node name="speed" type="Node2D" parent="Hero"]
script = ExtResource("3")

[connection signal="hit" from="Hero" to="Hero" method="_on_hit"]
`,
};

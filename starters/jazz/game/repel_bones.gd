extends "res://kit/draw/tools/bones.gd"
## The repel: the hero's "turned" move as this fight shows it (art/repel.png). game/moment.gd puts it on him for that move.
##   clash    the blade across, meeting the blow: this picture stands while the game holds its breath
##   bind     pressed low under the weight of it
##   throw    hips up and through, the blade whips upward: the horn is thrown away
##   open     high and long, held, then home
## He is painted as his other pictures are (tools/pictures/arcade, needs Blender; the picture is kept in art/). After a change, in a new game, then copy it here:
##   godot --headless -s game/repel_bones.gd
##   mkdir -p repel_work art && python3.13 <studio>/tools/pictures/arcade/bake.py wanderer repel.json repel_work
##   python3.13 <studio>/tools/pictures/arcade/sheet.py repel_work repel.json art/repel

const POSES: Dictionary = {
	"r_clash": {"from": "ready", "hip": [-0.04, -0.82], "lean": 10, "curl": 6, "twist": 0.5, "neck": -4, "hand_n": [0.70, -0.14], "bend_n": 1, "hand_f": [0.66, -0.04], "bend_f": 1, "grip": 1,
		"blade": -72, "foot_n": [-0.52, 0, 16], "foot_f": [0.44, 0, 0], "wind": [10, -3]},
	"r_bind": {"from": "r_clash", "hip": [-0.14, -0.66], "lean": 26, "curl": 14, "twist": -0.5, "neck": -16, "look": -8, "hand_n": [0.40, 0.26], "hand_f": [0.38, 0.34], "blade": -34,
		"foot_n": [-0.62, 0, 24], "foot_f": [0.46, 0, 0], "wind": [5, -2]},
	"r_throw": {"from": "r_clash", "hip": [0.20, -0.96], "lean": 6, "curl": -6, "twist": 0.8, "stretch": 1.07, "neck": -8, "hand_n": [0.84, -0.62], "hand_f": [0.60, -0.50], "blade": -108,
		"foot_n": [-0.56, 0, 44], "foot_f": [0.62, 0, 0], "wind": [-12, 8]},
	"r_open": {"from": "r_clash", "hip": [0.14, -0.97], "lean": -12, "curl": -14, "twist": 0.9, "stretch": 1.03, "neck": 8, "look": 6, "hand_n": [0.14, -0.98], "grip": 0, "hand_f": [-0.66, 0.24], "bend_f": -1,
		"blade": -156, "foot_n": [-0.50, 0, 26], "foot_f": [0.58, 0, 0], "wind": [-8, 4]},
}
const MOVE: Dictionary = {"phases": {"active": 18}, "whole": true, "pictures": 14, "blown": [8, -4], "keys": [[-1, "r_clash"],
	[0, "r_clash", {"ease": "linear", "hold": 2}], [4, "r_bind", {"ease": "out", "hold": 1}], [6, "r_throw", "snap"], [8, "r_open", {"ease": "out", "hold": 5}], [17, "ready", "both"]]}


func _init() -> void:
	var from: Dictionary = (load("res://game/hero_body.gd") as GDScript).get_script_constant_map().BODY.duplicate()
	var moves: Dictionary = from.get("own_moves", {}).duplicate()
	var poses: Dictionary = from.get("own_poses", {}).duplicate()
	moves["turned"] = MOVE
	poses.merge(POSES, true)
	from["own_moves"] = moves
	from["own_poses"] = poses
	_shown(DrwBody.make(from), {"clips": "turned", "out": "repel.json"})

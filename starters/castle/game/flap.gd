class_name GameFlap
extends RefCounted
## The moves of the one that flies: two wings (its arms), a body that hangs between them. It has only the clips that its pattern asks for
## (ActPattern.CLIPS). How a pose is written: the top of kit/draw/drw_moves.gd.

const HOVER: Dictionary = {"from": "stand", "hip": [0, -1.0], "lean": 0, "curl": 0, "air": 1, "hand_n": [-0.5, -0.7], "hand_f": [0.5, -0.7], "bend_n": -1, "bend_f": 1, "foot_n": [-0.3, -0.5, 50], "foot_f": [0.2, -0.5, 40]}
const BEAT_N: Array = [[0.0, [-0.62, -0.74]], [0.30, [-0.96, 0.0]], [0.5, [-0.72, 0.56]], [0.75, [-0.92, -0.10]]]
const BEAT_F: Array = [[0.0, [0.62, -0.74]], [0.30, [0.96, 0.0]], [0.5, [0.72, 0.56]], [0.75, [0.92, -0.10]]]

const ALL: Dictionary = {
	"idle": {"phases": {"loop": 22}, "pictures": 9, "keys": [[0.0, HOVER]], "tracks": {"hand_n": BEAT_N, "hand_f": BEAT_F, "hip": [[0.0, [0, -0.94]], [0.5, [0, -1.14]]]}},
	"walk_f": {"phases": {"loop": 18}, "pictures": 9, "keys": [[0.0, HOVER]], "tracks": {"hand_n": BEAT_N, "hand_f": BEAT_F, "hip": [[0.0, [0, -0.94]], [0.5, [0, -1.14]]], "lean": [[0.0, 10.0], [0.5, 16.0]]}},
	# It rises, the wings go up and stay there, and it shivers: then it folds itself and falls on him, tip first.
	"flying_kick": {"phases": {"startup": 32, "active": 44, "recovery": 44}, "pictures": {"startup": [0, 5, 10, 16, 20, 24, 28], "active": [0, 4, 10, 22, 32, 40], "recovery": [2, 12, 22, 32]}, "keys": [
		[-1, HOVER], [10, {"from": HOVER, "hip": [0, -1.24], "lean": -14, "hand_n": [-0.42, -0.90], "hand_f": [0.42, -0.90], "stretch": 1.10}, "out"], [18, {"from": HOVER, "hip": [0, -1.30], "lean": -22, "hand_n": [-0.34, -0.94], "hand_f": [0.34, -0.94], "stretch": 1.16}],
		[23, {"from": HOVER, "hip": [0, -1.27], "lean": -26, "hand_n": [-0.44, -0.90], "hand_f": [0.44, -0.90], "stretch": 1.10}], [30, {"from": HOVER, "hip": [0, -1.32], "lean": -30, "hand_n": [-0.30, -0.95], "hand_f": [0.30, -0.95], "stretch": 1.18}],
		[32, {"from": HOVER, "hip": [0, -1.5], "lean": 116, "hand_n": [-0.60, 0.72], "hand_f": [-0.10, 0.90], "stretch": 1.14}, {"ease": "linear", "hold": 12}], [58, {"from": HOVER, "hip": [0, -1.4], "lean": 74, "hand_n": [-0.86, 0.40], "hand_f": [0.5, 0.80], "stretch": 1.06}, "both"],
		[75, {"from": HOVER, "hip": [0, -1.15], "lean": 24, "hand_n": [-0.94, -0.20], "hand_f": [0.94, -0.20]}, "both"], [98, {"from": HOVER, "lean": 4, "hand_n": [-0.72, 0.56], "hand_f": [0.72, 0.56]}, "both"], [119, HOVER, "both"]]},
	"hit_mid": {"phases": {"stun": 14}, "whole": true, "pictures": {"stun": [0, 4, 9]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "lean": -40, "hand_n": [-0.7, 0.6], "hand_f": [0.7, 0.6]}], [13, HOVER, "both"]]},
	"dizzy": {"phases": {"loop": 30}, "pictures": 5, "keys": [[0.0, HOVER]], "tracks": {"lean": [[0.0, -24.0], [0.5, 24.0]], "hand_n": [[0.0, [-0.7, 0.6]], [0.5, [-0.8, 0.3]]]}},
	"launched": {"phases": {"stun": 17}, "whole": true, "pictures": {"stun": [0, 8, 16]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "spin": 0}], [16, {"from": HOVER, "spin": -160}]]},
	"knockdown": {"phases": {"stun": 27}, "whole": true, "pictures": {"stun": [0, 10, 20]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "hip": [0, -0.4], "lean": -80, "hand_n": [-0.9, 0.2], "hand_f": [0.9, 0.2]}], [26, HOVER, "both"]]},
	# It turns inside out and is gone.
	"ko": {"phases": {"stun": 34}, "pictures": {"stun": [0, 3, 7, 12, 18, 26]}, "keys": [[-1, HOVER], [1, {"from": HOVER, "lean": -30, "hand_n": [-0.4, -0.92], "hand_f": [0.4, -0.92]}], [33, {"from": HOVER, "spin": -320, "hip": [0, -0.7], "hand_n": [-0.16, -0.95], "hand_f": [0.16, -0.95], "stretch": 0.8}, "in"]]},
}

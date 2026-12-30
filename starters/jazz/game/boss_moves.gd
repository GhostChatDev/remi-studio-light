class_name GameBossMoves
extends RefCounted
## The musician's own moves (how a move is written: the top of kit/draw/drw_moves.gd). Each warning is a shape of its own, also in black:
## blow: the horn straight up, tall and thin. stomp: squatting wide, a knee high. sweep: leaning far back, the horn behind him.

const POSES: Dictionary = {
	"stand": {"twist": 0, "stretch": 1.0, "bend_n": 1, "reach": 1.0, "roll": 0, "loose": 0, "spin": 0, "air": 0, "wind": [0, 0], "hip": [-0.02, -0.96], "lean": 4, "curl": 6, "neck": 0, "look": 6, "hand_n": [0.52, 0.34], "hand_f": [0.46, 0.50], "bend_f": 1, "grip": 1,
		"blade": 58, "foot_n": [-0.30, 0, 0], "foot_f": [0.28, 0, 0]},
	"horn_up": {"from": "stand", "hip": [-0.06, -1.0], "lean": -12, "curl": -10, "stretch": 1.1, "neck": -16, "look": -24, "hand_n": [0.18, -0.96], "hand_f": [0.30, -0.80], "blade": -92,
		"foot_n": [-0.20, 0, 0], "foot_f": [0.18, 0, 0]},
	"blast": {"from": "stand", "hip": [0.20, -0.82], "lean": 22, "curl": 4, "neck": -12, "look": -6, "hand_n": [0.94, -0.10], "hand_f": [0.80, 0.02], "blade": -4,
		"foot_n": [-0.62, 0, 22], "foot_f": [0.66, 0, 0]},
	"knee_up": {"from": "stand", "hip": [-0.10, -0.92], "lean": -6, "curl": 2, "hand_n": [0.20, -0.30], "hand_f": [-0.40, -0.30], "bend_f": -1, "grip": 0, "blade": -40,
		"foot_n": [-0.44, 0, 0], "foot_f": [0.56, -0.72, -10]},
	"stamped": {"from": "stand", "hip": [0.02, -0.56], "lean": 28, "curl": 14, "neck": -18, "hand_n": [0.60, 0.50], "hand_f": [-0.55, 0.25], "bend_f": -1, "grip": 0, "blade": 62,
		"foot_n": [-0.72, 0, 0], "foot_f": [0.74, 0, 0]},
	"leant_back": {"from": "stand", "hip": [-0.34, -0.80], "lean": -34, "curl": -20, "twist": -0.9, "neck": 28, "look": 16, "hand_n": [-0.86, -0.10], "hand_f": [-0.50, -0.20], "bend_f": -1,
		"blade": 178, "foot_n": [-0.60, 0, 0], "foot_f": [0.62, -0.08, -26]},
	"swung": {"from": "stand", "hip": [0.20, -0.70], "lean": 30, "curl": 10, "twist": 0.9, "neck": -12, "hand_n": [0.96, 0.24], "hand_f": [0.70, 0.30], "blade": 14,
		"foot_n": [-0.66, 0, 30], "foot_f": [0.72, 0, 0]},
	# His blow thrown back: the horn flung up behind him, a step caught late.
	"flung_back": {"from": "stand", "hip": [-0.34, -0.90], "lean": -30, "curl": -24, "twist": -0.7, "neck": -24, "look": -28, "hand_n": [-0.20, -1.0], "hand_f": [0.82, -0.30], "bend_f": -1, "grip": 0, "blade": -150,
		"foot_n": [-0.78, 0, 0], "foot_f": [0.36, -0.30, -24], "wind": [8, -3]},
}

const ALL: Dictionary = {
	"recoil": {"phases": {"stun": 24}, "whole": true, "pictures": 12, "keys": [[-1, "stand"], [3, "flung_back", {"ease": "out", "hold": 9}], [16, {"from": "flung_back", "hip": [-0.28, -0.72], "lean": -10, "foot_f": [0.50, 0, 0]}, "in"], [23, "stand", "both"]]},
	# He sways on the beat: one round is two beats.
	"idle": {"phases": {"loop": 60}, "pictures": 8, "keys": [[0.0, "stand"], [0.25, {"from": "stand", "hip": [-0.02, -0.90], "look": 14, "curl": 10}], [0.5, "stand"],
		[0.75, {"from": "stand", "hip": [0.02, -0.90], "look": 0, "blade": 50}], [1.0, "stand"]]},
	"blow": {"phases": {"startup": 30, "active": 8, "recovery": 20}, "keys": [[-1, "stand"], [10, "horn_up", {"ease": "out", "hold": 16}], [30, "blast", "snap"], [34, "blast"],
		[38, {"from": "blast", "lean": 28, "blade": 6}], [58, "stand"]]},
	"stomp": {"phases": {"startup": 30, "active": 8, "recovery": 20}, "keys": [[-1, "stand"], [12, "knee_up", {"ease": "out", "hold": 14}], [30, "stamped", "snap"], [38, "stamped"], [58, "stand"]]},
	"sweep": {"phases": {"startup": 30, "active": 8, "recovery": 20}, "keys": [[-1, "stand"], [12, "leant_back", {"ease": "out", "hold": 14}], [30, "swung", "snap"], [34, "swung"],
		[40, {"from": "swung", "blade": 60, "lean": 36}], [58, "stand"]]},
}

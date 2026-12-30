class_name GameFoeMoves
extends RefCounted
## The moves of everything that boils: KETTLE, STOVE, WINGS for the one that flies, BIG for the boiler at the end.
## Each has only the clips its pattern asks for (ActPattern.CLIPS). How a pose is written: the top of kit/draw/drw_moves.gd.

const STAND: Dictionary = {"from": "stand", "hand_n": [0.5, 0.7], "hand_f": [0.4, 0.7], "blade": 60}

const KO: Dictionary = {"phases": {"stun": 34}, "pictures": {"stun": [0, 2, 4, 7, 11, 16, 22, 28]}, "keys": [[-1, STAND], [1, {"from": "thrown", "loose": 0.5}], [5, {"from": "thrown", "lean": -40, "loose": 0.9}, "out"],
	[33, {"from": "thrown", "hip": [-0.10, -0.90], "lean": -76, "loose": 1.5, "foot_n": [0.90, -0.90, -60], "foot_f": [1.10, -1.20, -70]}, "in"]]}

const KETTLE: Dictionary = {
	"idle": DrwFoeMoves.ALL.idle, "walk_f": DrwFoeMoves.ALL.walk_f, "hit_mid": DrwFoeMoves.ALL.hit_mid, "launched": DrwFoeMoves.ALL.launched,
	"knockdown": DrwFoeMoves.ALL.knockdown, "dizzy": DrwFoeMoves.ALL.dizzy, "ko": KO,
	# It swells, the lid dances, it leans back: then out with it, spout first.
	"projectile": {"phases": {"startup": 34, "active": 21, "recovery": 26}, "pictures": {"startup": [0, 4, 8, 12, 16, 20, 23, 26, 29, 32], "active": [0, 3, 6, 12], "recovery": [2, 10, 18]}, "keys": [
		[-1, STAND], [6, {"from": STAND, "hip": [0.02, -0.80], "stretch": 0.92, "lean": 8}, "out"], [14, {"from": STAND, "hip": [-0.10, -0.92], "stretch": 1.06, "lean": -8, "loose": 0.10}, "both"],
		[18, {"from": STAND, "hip": [-0.10, -0.90], "stretch": 1.02, "lean": -9, "loose": 0.02}], [22, {"from": STAND, "hip": [-0.14, -0.92], "stretch": 1.10, "lean": -13, "loose": 0.16}], [26, {"from": STAND, "hip": [-0.14, -0.90], "stretch": 1.05, "lean": -13, "loose": 0.04}],
		[32, {"from": STAND, "hip": [-0.20, -0.88], "stretch": 1.13, "lean": -18, "loose": 0.22, "foot_f": [0.44, -0.08, -20]}, {"ease": "out", "hold": 1}],
		[34, {"from": STAND, "hip": [0.10, -0.82], "stretch": 0.96, "lean": 7, "loose": 0.0, "foot_n": [-0.5, 0, 14], "foot_f": [0.5, 0, 0]}, {"ease": "linear", "hold": 3}],
		[46, {"from": STAND, "hip": [0.0, -0.86], "stretch": 0.98, "lean": 2, "foot_n": [-0.5, 0, 6], "foot_f": [0.5, 0, 0]}, "both"], [80, STAND, "both"]]},
}

const STOVE: Dictionary = {
	"idle": DrwFoeMoves.ALL.idle, "walk_f": DrwFoeMoves.ALL.walk_f, "hit_mid": DrwFoeMoves.ALL.hit_mid, "launched": DrwFoeMoves.ALL.launched,
	"knockdown": DrwFoeMoves.ALL.knockdown, "dizzy": DrwFoeMoves.ALL.dizzy, "ko": KO,
	# Back, a stamp, and off.
	"shoulder": {"phases": {"startup": 36, "active": 21, "recovery": 26}, "pictures": {"startup": [0, 5, 10, 15, 20, 25, 30, 34], "active": [0], "recovery": [2, 12, 22]}, "keys": [
		[-1, STAND], [8, {"from": STAND, "hip": [-0.16, -0.80], "lean": -14, "foot_f": [0.40, -0.30, -30]}, "out"], [14, {"from": STAND, "hip": [-0.10, -0.74], "lean": 6, "stretch": 0.94, "foot_f": [0.40, 0, 0]}, "in"],
		[22, {"from": STAND, "hip": [-0.20, -0.82], "lean": -16, "foot_f": [0.40, -0.34, -30], "loose": 0.06}, "out"], [28, {"from": STAND, "hip": [-0.14, -0.72], "lean": 8, "stretch": 0.92, "foot_f": [0.40, 0, 0]}, "in"],
		[34, {"from": STAND, "hip": [-0.26, -0.74], "lean": 12, "stretch": 0.95, "foot_n": [-0.6, 0, 10]}, {"ease": "out", "hold": 1}],
		[36, {"from": STAND, "hip": [0.14, -0.84], "lean": 24, "foot_n": [-0.7, 0, 40], "foot_f": [0.6, 0, 0]}, "linear"], [60, {"from": STAND, "hip": [-0.10, -0.78], "lean": -8, "foot_f": [0.6, 0, -16]}, "both"], [82, STAND, "both"]]},
	"rush": {"phases": {"loop": 16}, "pictures": 8, "stride": 2.4, "other_leg": true, "twice": ["hip"], "keys": [[0.0, {"from": STAND, "lean": 22, "neck": -10}]], "tracks": {
		"foot_n": [[0.0, [0.56, 0, -16]], [0.08, [0.3, 0, 0]], [0.40, [0, 0, 20]], [0.50, [0, 0, 60]], [0.66, [-0.40, -0.50, 80]], [0.86, [0.56, -0.40, -10]]], "hip": [[0.0, [0.10, -0.86]], [0.14, [0.12, -0.78]], [0.36, [0.10, -0.94]]]}},
}

const HOVER: Dictionary = {"from": "stand", "hip": [0, -1.0], "lean": 0, "curl": 0, "air": 1, "hand_n": [-0.5, -0.7], "hand_f": [0.5, -0.7], "bend_n": -1, "bend_f": 1, "foot_n": [-0.3, -0.5, 50], "foot_f": [0.2, -0.5, 40]}
const BEAT_N: Array = [[0.0, [-0.55, -0.78]], [0.30, [-0.95, 0.0]], [0.5, [-0.62, 0.62]], [0.75, [-0.90, -0.10]]]
const BEAT_F: Array = [[0.0, [0.55, -0.78]], [0.30, [0.95, 0.0]], [0.5, [0.62, 0.62]], [0.75, [0.90, -0.10]]]

const WINGS: Dictionary = {
	"idle": {"phases": {"loop": 14}, "pictures": 7, "keys": [[0.0, HOVER]], "tracks": {"hand_n": BEAT_N, "hand_f": BEAT_F, "hip": [[0.0, [0, -0.96]], [0.5, [0, -1.10]]], "loose": [[0.0, 0.0], [0.5, 0.05]]}},
	"walk_f": {"phases": {"loop": 14}, "pictures": 7, "keys": [[0.0, HOVER]], "tracks": {"hand_n": BEAT_N, "hand_f": BEAT_F, "hip": [[0.0, [0, -0.96]], [0.5, [0, -1.10]]], "lean": [[0.0, 8.0], [0.5, 12.0]]}},
	# The wings go up and stay, it tips over: one drop.
	"projectile": {"phases": {"startup": 30, "active": 10, "recovery": 24}, "pictures": {"startup": [0, 4, 8, 14, 20, 26], "active": [0, 4], "recovery": [2, 10, 18]}, "keys": [
		[-1, HOVER], [10, {"from": HOVER, "lean": -16, "hand_n": [-0.4, -0.9], "hand_f": [0.4, -0.9], "stretch": 1.08, "loose": 0.12}, "out"], [28, {"from": HOVER, "lean": -24, "hand_n": [-0.3, -0.95], "hand_f": [0.3, -0.95], "stretch": 1.14, "loose": 0.2}, "both"],
		[30, {"from": HOVER, "lean": 34, "hand_n": [-0.95, 0.1], "hand_f": [0.95, 0.1], "stretch": 0.94}, {"ease": "linear", "hold": 4}], [62, HOVER, "both"]]},
	"hit_mid": {"phases": {"stun": 14}, "whole": true, "pictures": {"stun": [0, 4, 9]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "lean": -40, "loose": 0.4, "hand_n": [-0.7, 0.6], "hand_f": [0.7, 0.6]}], [13, HOVER, "both"]]},
	"dizzy": {"phases": {"loop": 30}, "pictures": 5, "keys": [[0.0, HOVER]], "tracks": {"lean": [[0.0, -24.0], [0.5, 24.0]], "hand_n": [[0.0, [-0.7, 0.6]], [0.5, [-0.8, 0.3]]]}},
	"launched": {"phases": {"stun": 17}, "whole": true, "pictures": {"stun": [0, 8, 16]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "spin": 0, "loose": 0.3}], [16, {"from": HOVER, "spin": -160, "loose": 0.3}]]},
	"knockdown": {"phases": {"stun": 27}, "whole": true, "pictures": {"stun": [0, 10, 20]}, "keys": [[-1, HOVER], [0, {"from": HOVER, "hip": [0, -0.4], "lean": -80, "hand_n": [-0.9, 0.2], "hand_f": [0.9, 0.2]}], [26, HOVER, "both"]]},
	"ko": {"phases": {"stun": 34}, "pictures": {"stun": [0, 3, 7, 12, 18, 26]}, "keys": [[-1, HOVER], [1, {"from": HOVER, "lean": -30, "loose": 0.6}], [33, {"from": HOVER, "spin": -300, "loose": 2.4, "hand_n": [-0.2, 0.9], "hand_f": [0.2, 0.9]}, "in"]]},
}

const HUGE: Dictionary = {"from": "stand", "hip": [0, -0.94], "lean": 2, "curl": 0, "hand_n": [0.30, 0.86], "hand_f": [0.50, 0.76], "foot_n": [-0.55, 0, 0], "foot_f": [0.55, 0, 0], "neck": 0, "look": 0}

const BIG: Dictionary = {
	"idle": {"phases": {"loop": 80}, "pictures": 8, "keys": [[0.0, HUGE]], "tracks": {"stretch": [[0.0, 0.97], [0.45, 1.04]], "hip": [[0.0, [0, -0.90]], [0.45, [0, -0.97]]], "hand_n": [[0.1, [0.30, 0.88]], [0.6, [0.36, 0.76]]], "hand_f": [[0.15, [0.50, 0.78]], [0.65, [0.56, 0.66]]]}},
	"walk_f": {"phases": {"loop": 56}, "pictures": 8, "stride": 1.6, "other_leg": true, "twice": ["hip"], "keys": [[0.0, HUGE]], "tracks": {
		"foot_n": [[0.0, [0.50, 0, -14]], [0.08, [0.3, 0, 0]], [0.46, [0, 0, 8]], [0.55, [0, 0, 30]], [0.70, [-0.2, -0.30, 24]], [0.88, [0.48, -0.24, -10]]], "hip": [[0.0, [0.0, -0.88]], [0.12, [0.0, -0.82]], [0.34, [0.0, -0.97]]],
		"lean": [[0.0, 7.0], [0.5, 1.0]], "hand_n": [[0.0, [-0.2, 0.9]], [0.5, [0.7, 0.6]]], "hand_f": [[0.0, [0.8, 0.5]], [0.5, [0.1, 0.9]]]}},
	# Its breath: the door in its belly opens, both fists back, and out come the sparks.
	"projectile": {"phases": {"startup": 40, "active": 21, "recovery": 40}, "pictures": {"startup": [0, 8, 16, 28], "active": [0, 6], "recovery": [6, 24]}, "keys": [
		[-1, HUGE], [18, {"from": HUGE, "hip": [-0.16, -0.90], "lean": -12, "stretch": 1.05, "hand_n": [-0.5, 0.5], "hand_f": [-0.3, 0.5]}, {"ease": "out", "hold": 18}],
		[40, {"from": HUGE, "hip": [0.10, -0.80], "lean": 9, "stretch": 0.95, "hand_n": [-0.7, 0.2], "hand_f": [-0.5, 0.2]}, {"ease": "linear", "hold": 12}], [100, HUGE, "both"]]},
	# Both fists over its head and down: the ground runs.
	"overhead": {"phases": {"startup": 44, "active": 6, "recovery": 44}, "pictures": {"startup": [0, 6, 12, 20, 32, 41], "active": [0], "recovery": [4, 20, 34]}, "keys": [
		[-1, HUGE], [22, {"from": HUGE, "hip": [-0.10, -0.97], "lean": -12, "stretch": 1.06, "hand_n": [0.2, -0.95], "hand_f": [0.35, -0.9], "bend_n": -1, "bend_f": -1}, {"ease": "both", "hold": 17}],
		[44, {"from": HUGE, "hip": [0.16, -0.56], "lean": 22, "stretch": 0.92, "hand_n": [0.75, 0.66], "hand_f": [0.8, 0.6], "foot_n": [-0.7, 0, 10], "foot_f": [0.7, 0, 0]}, {"ease": "linear", "hold": 14}], [93, HUGE, "both"]]},
	"throw_item": {"phases": {"startup": 36, "active": 6, "recovery": 36}, "pictures": {"startup": [0, 8, 16, 28], "active": [0], "recovery": [8, 24]}, "keys": [
		[-1, HUGE], [18, {"from": HUGE, "hip": [-0.14, -0.80], "lean": 8, "hand_n": [-0.6, 0.7], "hand_f": [0.8, 0.0]}, {"ease": "both", "hold": 14}],
		[36, {"from": HUGE, "hip": [0.06, -0.97], "lean": -8, "stretch": 1.06, "hand_n": [0.6, -0.78], "bend_n": -1, "hand_f": [-0.3, 0.8]}, {"ease": "linear", "hold": 6}], [77, HUGE, "both"]]},
	# Full of steam: it shakes with all its plates open.
	"super_pose": {"phases": {"startup": 40, "active": 40, "recovery": 40}, "pictures": {"startup": [0, 10, 20, 32], "active": [0, 5, 10, 15], "recovery": [10, 30]}, "keys": [
		[-1, HUGE], [20, {"from": HUGE, "hip": [0, -0.74], "lean": 6, "stretch": 0.92, "hand_n": [0.5, 0.5], "hand_f": [0.6, 0.5]}, {"ease": "both", "hold": 16}], [40, {"from": HUGE, "hip": [0, -1.0], "lean": -4, "stretch": 1.10, "hand_n": [-0.85, -0.3], "hand_f": [0.9, -0.4], "loose": 0.5}, "linear"],
		[45, {"from": HUGE, "hip": [0.04, -0.98], "lean": 2, "stretch": 1.07, "hand_n": [-0.9, -0.2], "hand_f": [0.95, -0.3], "loose": 0.4}], [50, {"from": HUGE, "hip": [-0.04, -1.0], "lean": -3, "stretch": 1.10, "hand_n": [-0.85, -0.35], "hand_f": [0.88, -0.42], "loose": 0.55}],
		[55, {"from": HUGE, "hip": [0.03, -0.98], "lean": 3, "stretch": 1.08, "hand_n": [-0.92, -0.25], "hand_f": [0.93, -0.35], "loose": 0.42}, {"hold": 24}], [119, HUGE, "both"]]},
	"dizzy": {"phases": {"loop": 60}, "pictures": 6, "keys": [[0.0, {"from": HUGE, "hip": [0, -0.72], "loose": 0.15, "hand_n": [0.4, 0.9], "hand_f": [0.5, 0.86]}]], "tracks": {"lean": [[0.0, -8.0], [0.5, 12.0]], "neck": [[0.1, -16.0], [0.6, 16.0]]}},
	"ko": {"phases": {"stun": 110}, "pictures": {"stun": [0, 8, 16, 26, 40, 60, 90]}, "keys": [[-1, HUGE], [2, {"from": HUGE, "lean": -16, "loose": 0.3, "hand_n": [-0.8, -0.4], "hand_f": [0.9, -0.5]}, "out"], [30, {"from": HUGE, "hip": [0, -0.66], "lean": 10, "loose": 0.6, "stretch": 0.94, "hand_n": [0.3, 0.9]}, "both"],
		[60, {"from": HUGE, "hip": [0.1, -0.45], "lean": 24, "loose": 1.1, "stretch": 0.86, "hand_n": [0.6, 0.8], "hand_f": [0.7, 0.7]}, "both"], [109, {"from": HUGE, "hip": [0.16, -0.36], "lean": 34, "loose": 1.9, "stretch": 0.8, "hand_n": [0.7, 0.7], "hand_f": [0.8, 0.6]}, "both"]]},
}

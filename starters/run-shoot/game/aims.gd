class_name GameAims
extends RefCounted
## His pictures while he shoots: he points with what he has in his hand, and the light leaves its tip. Part of the body (own_moves in hero_body.gd), so
## after a change bake the hero again. How a pose is written: the top of kit/draw/drw_moves.gd. "reach" below 1: held short, like a wand.
## Standing: aim_f, aim_upf, aim_up. The picture of step 0 is the kick of the shot, then the arm comes back. Running: run_aim, run_aim_up, legs of "run".
## In the air: air_f, air_upf, air_up, air_downf, air_down. Low: crouch_aim. Which one he shows: gunner.gd.

const STEADY: Dictionary = {"from": "ready", "hip": [-0.06, -0.88], "lean": 5, "curl": 4, "twist": 0.9, "neck": 0, "look": 0, "hand_n": [0.96, 0.06], "bend_n": 1, "hand_f": [-0.52, 0.52], "bend_f": 1,
	"blade": 0, "reach": 0.55, "foot_n": [-0.42, 0, 8], "foot_f": [0.36, 0, 0], "wind": [-2, 0]}
const RUN_FEET: Array = [[0.0, [0.46, 0, -16]], [0.05, [0.3, 0, 0]], [0.21, [0, 0, 8]], [0.335, [0, 0, 60]], [0.42, [-0.82, -0.26, 86]], [0.54, [-0.58, -0.52, 100]], [0.69, [0.06, -0.46, 52]], [0.82, [0.56, -0.34, 8]], [0.92, [0.70, -0.13, -14]]]
const RUN_HIP: Array = [[0.0, [0.03, -0.91]], [0.07, [0.05, -0.855]], [0.20, [0.05, -0.92]], [0.335, [0.04, -1.0]], [0.42, [0.03, -1.03]]]
const RUN_STRETCH: Array = [[0.0, 1.0], [0.08, 0.95], [0.36, 1.05]]
const RUN_ARM: Array = [[0.0, [-0.72, 0.30]], [0.5, [-0.40, 0.62]]]

const ALL: Dictionary = {
	# the blows of armory.gd, for whoever comes too near: they are drawn in moves.gd
	"stab": GameMoves.ALL.stab,
	"stab_far": GameMoves.ALL.stab_far,
	"flick_1": GameMoves.ALL.flick_1,
	"flick_2": GameMoves.ALL.flick_2,
	"mow": GameMoves.ALL.mow,
	"hook_in": GameMoves.ALL.hook_in,
	"aim_f": {"phases": {"active": 10}, "whole": true, "pictures": {"active": [0, 2, 5, 9]}, "keys": [
		[-1, STEADY], [0, {"from": STEADY, "hip": [-0.14, -0.86], "lean": -9, "curl": -8, "twist": 0.3, "neck": 6, "hand_n": [0.66, -0.16], "hand_f": [-0.76, 0.20], "blade": -20, "wind": [7, -3]}],
		[2, {"from": STEADY, "hip": [-0.12, -0.86], "lean": -4, "twist": 0.6, "hand_n": [0.82, -0.08], "blade": -10, "wind": [3, -1]}, "out"], [9, STEADY, "both"]]},
	"aim_upf": {"phases": {"active": 10}, "whole": true, "pictures": {"active": [0, 2, 5, 9]}, "keys": [
		[-1, {"from": STEADY, "lean": -5, "curl": -6, "neck": -6, "look": -22, "hand_n": [0.68, -0.66], "blade": -45}],
		[0, {"from": STEADY, "hip": [-0.13, -0.82], "lean": -15, "curl": -10, "twist": 0.4, "neck": -4, "look": -24, "hand_n": [0.40, -0.58], "hand_f": [-0.70, 0.40], "blade": -64, "wind": [5, 4]}],
		[2, {"from": STEADY, "hip": [-0.10, -0.85], "lean": -9, "curl": -8, "neck": -6, "look": -22, "hand_n": [0.56, -0.62], "blade": -53}, "out"],
		[9, {"from": STEADY, "lean": -5, "curl": -6, "neck": -6, "look": -22, "hand_n": [0.68, -0.66], "blade": -45}, "both"]]},
	"aim_up": {"phases": {"active": 10}, "whole": true, "pictures": {"active": [0, 2, 5, 9]}, "keys": [
		[-1, {"from": STEADY, "lean": -8, "curl": -10, "neck": -12, "look": -44, "hand_n": [0.34, -0.91], "blade": -90}],
		[0, {"from": STEADY, "hip": [-0.06, -0.78], "lean": -10, "curl": -8, "twist": 0.5, "neck": -10, "look": -44, "hand_n": [0.36, -0.58], "hand_f": [-0.60, 0.60], "blade": -97, "wind": [0, 6]}],
		[2, {"from": STEADY, "hip": [-0.06, -0.83], "lean": -9, "curl": -9, "neck": -12, "look": -44, "hand_n": [0.35, -0.76], "blade": -93}, "out"],
		[9, {"from": STEADY, "lean": -8, "curl": -10, "neck": -12, "look": -44, "hand_n": [0.34, -0.91], "blade": -90}, "both"]]},
	"crouch_aim": {"phases": {"active": 10}, "whole": true, "pictures": {"active": [0, 2, 5, 9]}, "keys": [
		[-1, {"from": "crouch@0", "lean": 26, "twist": 0.9, "hand_n": [0.90, 0.36], "hand_f": [-0.50, 0.50], "blade": 0, "reach": 0.55}],
		[0, {"from": "crouch@0", "hip": [-0.16, -0.54], "lean": 14, "twist": 0.4, "hand_n": [0.62, 0.24], "hand_f": [-0.70, 0.30], "blade": -16, "reach": 0.55, "wind": [7, -3]}],
		[2, {"from": "crouch@0", "hip": [-0.12, -0.54], "lean": 20, "twist": 0.7, "hand_n": [0.78, 0.30], "hand_f": [-0.60, 0.40], "blade": -8, "reach": 0.55}, "out"],
		[9, {"from": "crouch@0", "lean": 26, "twist": 0.9, "hand_n": [0.90, 0.36], "hand_f": [-0.50, 0.50], "blade": 0, "reach": 0.55}, "both"]]},
	"run_aim": {"phases": {"loop": 22}, "pictures": 11, "stride": 3.286, "other_leg": true, "twice": ["hip", "lean", "stretch"],
		"keys": [[0.0, {"bend_n": 1, "bend_f": 1, "grip": 0, "reach": 0.55, "twist": 0.8, "wind": [-7, -5], "neck": -4, "look": 0, "curl": 4, "spin": 0, "air": 0, "hand_n": [0.95, 0.10], "blade": 0}]],
		"tracks": {"foot_f": RUN_FEET, "hip": RUN_HIP, "stretch": RUN_STRETCH, "lean": [[0.0, 13.0], [0.09, 16.0], [0.36, 11.0]], "hand_f": RUN_ARM}},
	"run_aim_up": {"phases": {"loop": 22}, "pictures": 11, "stride": 3.286, "other_leg": true, "twice": ["hip", "lean", "stretch"],
		"keys": [[0.0, {"bend_n": 1, "bend_f": 1, "grip": 0, "reach": 0.55, "twist": 0.8, "wind": [-7, -5], "neck": -14, "look": -24, "curl": -4, "spin": 0, "air": 0, "hand_n": [0.68, -0.66], "blade": -45}]],
		"tracks": {"foot_f": RUN_FEET, "hip": RUN_HIP, "stretch": RUN_STRETCH, "lean": [[0.0, 10.0], [0.09, 13.0], [0.36, 8.0]], "hand_f": RUN_ARM}},
	"air_f": {"phases": {"active": 6}, "whole": true, "pictures": {"active": [0, 5]}, "keys": [
		[-1, {"from": "floating", "lean": 6, "twist": 0.9, "hand_n": [0.95, 0.08], "hand_f": [-0.70, 0.10], "blade": 0, "reach": 0.55, "look": 0}],
		[0, {"from": "floating", "lean": -8, "twist": 0.3, "hand_n": [0.66, -0.14], "hand_f": [-0.84, -0.10], "blade": -18, "reach": 0.55, "look": 0}],
		[5, {"from": "floating", "lean": 6, "twist": 0.9, "hand_n": [0.95, 0.08], "hand_f": [-0.70, 0.10], "blade": 0, "reach": 0.55, "look": 0}, "out"]]},
	"air_upf": {"phases": {"active": 6}, "whole": true, "pictures": {"active": [0, 5]}, "keys": [
		[-1, {"from": "floating", "lean": -4, "twist": 0.8, "hand_n": [0.68, -0.66], "hand_f": [-0.70, 0.30], "blade": -45, "reach": 0.55, "neck": -8, "look": -22}],
		[0, {"from": "floating", "lean": -14, "twist": 0.3, "hand_n": [0.42, -0.56], "hand_f": [-0.84, 0.10], "blade": -62, "reach": 0.55, "neck": -8, "look": -22}],
		[5, {"from": "floating", "lean": -4, "twist": 0.8, "hand_n": [0.68, -0.66], "hand_f": [-0.70, 0.30], "blade": -45, "reach": 0.55, "neck": -8, "look": -22}, "out"]]},
	"air_up": {"phases": {"active": 6}, "whole": true, "pictures": {"active": [0, 5]}, "keys": [
		[-1, {"from": "floating", "lean": -8, "twist": 0.6, "hand_n": [0.34, -0.91], "hand_f": [-0.60, 0.50], "blade": -90, "reach": 0.55, "neck": -12, "look": -44}],
		[0, {"from": "floating", "hip": [0, -1.20], "lean": -8, "twist": 0.4, "hand_n": [0.36, -0.58], "hand_f": [-0.70, 0.40], "blade": -97, "reach": 0.55, "neck": -12, "look": -44}],
		[5, {"from": "floating", "lean": -8, "twist": 0.6, "hand_n": [0.34, -0.91], "hand_f": [-0.60, 0.50], "blade": -90, "reach": 0.55, "neck": -12, "look": -44}, "out"]]},
	"air_downf": {"phases": {"active": 6}, "whole": true, "pictures": {"active": [0, 5]}, "keys": [
		[-1, {"from": "floating", "lean": 22, "curl": 12, "twist": 0.9, "hand_n": [0.66, 0.68], "hand_f": [-0.80, -0.20], "blade": 45, "reach": 0.55, "neck": 0, "look": 20}],
		[0, {"from": "floating", "hip": [0, -1.34], "lean": 12, "curl": 8, "twist": 0.4, "hand_n": [0.52, 0.40], "hand_f": [-0.88, -0.40], "blade": 30, "reach": 0.55, "neck": 0, "look": 18}],
		[5, {"from": "floating", "lean": 22, "curl": 12, "twist": 0.9, "hand_n": [0.66, 0.68], "hand_f": [-0.80, -0.20], "blade": 45, "reach": 0.55, "neck": 0, "look": 20}, "out"]]},
	"air_down": {"phases": {"active": 6}, "whole": true, "pictures": {"active": [0, 5]}, "keys": [
		[-1, {"from": "floating", "lean": 26, "curl": 16, "twist": 0.6, "hand_n": [0.34, 0.92], "hand_f": [-0.86, -0.30], "blade": 90, "reach": 0.55, "neck": 4, "look": 34, "foot_n": [-0.48, -0.70, 76], "foot_f": [0.06, -0.92, 40]}],
		[0, {"from": "floating", "hip": [0, -1.40], "lean": 20, "curl": 12, "twist": 0.4, "hand_n": [0.36, 0.56], "hand_f": [-0.90, -0.50], "blade": 84, "reach": 0.55, "neck": 4, "look": 32, "foot_n": [-0.48, -0.84, 76], "foot_f": [0.06, -1.04, 40]}],
		[5, {"from": "floating", "lean": 26, "curl": 16, "twist": 0.6, "hand_n": [0.34, 0.92], "hand_f": [-0.86, -0.30], "blade": 90, "reach": 0.55, "neck": 4, "look": 34, "foot_n": [-0.48, -0.70, 76], "foot_f": [0.06, -0.92, 40]}, "out"]]},
	# Guard and arts out of moves.gd, for whoever comes too near:
	"turn_away": GameMoves.ALL.turn_away,
	"turned": GameMoves.ALL.turned,
	"hold_guard": GameMoves.ALL.hold_guard,
	"held_blow": GameMoves.ALL.held_blow,
	"duck_under": GameMoves.ALL.duck_under,
	"lean_back": GameMoves.ALL.lean_back,
	"hip_throw": GameMoves.ALL.hip_throw,
	"shove": GameMoves.ALL.shove,
	"run_through": GameMoves.ALL.run_through,
}

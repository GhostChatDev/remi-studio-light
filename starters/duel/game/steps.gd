class_name GameSteps
extends RefCounted
## The moves that only a duel needs, as key poses for both bodies (hero_body.gd and foe_body.gd name them under own_moves and own_poses). How a pose is
## written: the top of kit/draw/drw_moves.gd. See one: kit/draw/tools/see.sh low_cut res://game/hero_body.gd      After a change bake both bodies again.

const POSES: Dictionary = {
	# On guard: the blade stands across, between him and the other one, and he sits behind it.
	"guard": {"from": "stance", "hip": [-0.12, -0.86], "lean": -4, "curl": 6, "twist": 0.6, "neck": 8, "look": 2, "hand_n": [0.62, 0.02], "bend_n": 1, "hand_f": [0.52, -0.10], "bend_f": 1, "grip": 1,
		"blade": -72, "foot_n": [-0.40, 0, 0], "foot_f": [0.30, 0, 0], "wind": [-1, 0]},
	"guard_hit": {"from": "guard", "hip": [-0.24, -0.82], "lean": -12, "hand_n": [0.44, 0.02], "hand_f": [0.36, -0.08], "blade": -84, "foot_n": [-0.46, 0, 0], "wind": [6, 1]},
	"guard_low": {"from": "guard", "hip": [-0.10, -0.60], "lean": 16, "curl": 10, "neck": -10, "hand_n": [0.60, 0.42], "hand_f": [0.50, 0.30], "blade": -58, "foot_n": [-0.40, 0, 14], "foot_f": [0.36, 0, 0]},
	"guard_low_hit": {"from": "guard_low", "hip": [-0.20, -0.58], "lean": 6, "hand_n": [0.42, 0.42], "hand_f": [0.34, 0.30], "blade": -72, "wind": [6, 1]},
	# The low cut: down on the far heel, the blade flat over the floor.
	"low_wind": {"from": "low_stance", "hip": [-0.18, -0.60], "lean": 20, "twist": -0.8, "hand_n": [-0.62, 0.36], "hand_f": [-0.30, 0.44], "bend_f": -1, "grip": 1, "blade": 176, "foot_n": [-0.42, 0, 14], "foot_f": [0.34, 0, 0], "wind": [-1, 0]},
	"low_hit": {"from": "low_wind", "hip": [0.10, -0.54], "lean": 40, "curl": 10, "twist": 1, "neck": -16, "look": -6, "hand_n": [0.80, 0.80], "hand_f": [-0.62, 0.10], "bend_f": 1, "grip": 0, "blade": 6, "foot_n": [-0.56, 0, 40], "foot_f": [0.62, 0, 0], "wind": [-9, -4]},
	"low_end": {"from": "low_hit", "lean": 34, "twist": 0.6, "hand_n": [0.74, 0.76], "blade": 2, "wind": [2, -6]},
	# He takes the other one by the collar and pulls him past himself.
	"grab": {"from": "stance", "hip": [0.10, -0.86], "lean": 20, "twist": -0.7, "hand_f": [0.96, -0.02], "bend_f": -1, "hand_n": [-0.52, 0.66], "blade": 150, "foot_n": [-0.44, 0, 24], "foot_f": [0.50, 0, 0], "wind": [-6, -2]},
	"pull": {"from": "grab", "hip": [-0.10, -0.80], "lean": -16, "curl": -6, "twist": 0.6, "hand_f": [0.30, -0.72], "hand_n": [-0.66, 0.42], "blade": 170, "foot_n": [-0.44, 0, 0], "foot_f": [0.40, 0, -8], "wind": [5, 2]},
	"cast": {"from": "pull", "hip": [-0.04, -0.72], "lean": 34, "curl": 12, "twist": 1, "hand_f": [-0.50, 0.66], "bend_f": 1, "hand_n": [0.30, 0.74], "blade": 60, "foot_n": [-0.48, 0, 20], "foot_f": [0.44, 0, 0], "wind": [-8, -6]},
	# Struck off his feet, along the ground, and up again.
	"thrown": {"from": "struck", "hip": [0, -0.98], "lean": -62, "curl": -16, "neck": -12, "hand_n": [0.70, -0.50], "hand_f": [0.60, -0.70], "blade": -60, "foot_n": [0.56, -0.66, -40], "foot_f": [0.80, -0.50, -40], "wind": [12, 4], "air": 1},
	"on_back": {"from": "thrown", "hip": [0.05, -0.30], "lean": -86, "curl": 0, "neck": 6, "look": 0, "hand_n": [0.52, -0.80], "bend_n": 1, "hand_f": [-0.30, -0.90], "bend_f": 1, "blade": 176, "foot_n": [0.98, -0.14, -60], "foot_f": [0.74, -0.10, 0], "wind": [0, -4], "air": 0},
	"bounced": {"from": "on_back", "hip": [0.05, -0.46], "lean": -78, "neck": -12, "hand_n": [0.66, -0.50], "hand_f": [0.10, -0.90], "blade": 150, "foot_n": [0.90, -0.34, -50], "foot_f": [0.74, -0.26, -30], "air": 1},
	"back_step": {"from": "stance", "hip": [-0.16, -0.98], "lean": -10, "curl": 8, "neck": 10, "hand_n": [0.70, 0.30], "hand_f": [0.60, 0.10], "blade": -20, "foot_n": [-0.44, -0.16, 30], "foot_f": [0.34, -0.10, -10], "wind": [9, 0], "air": 1},
	"up_high": {"from": "stance", "hip": [0, -0.97], "lean": -6, "curl": -8, "twist": 0.2, "neck": -6, "look": -10, "hand_n": [0.30, -0.95], "bend_n": 1, "hand_f": [-0.30, 0.72], "blade": -84, "foot_n": [-0.24, 0, 0], "foot_f": [0.26, 0, 0], "wind": [-2, 1]},

	# The stand of this duel: weight low between both feet, blade up in front, the free palm before it. All moves here begin and end in it. It has a name of its own,
	# so that the hero stands in other games as he always did.
	"stance": {"hip": [-0.07, -0.86], "lean": 8, "curl": 6, "twist": 0.35, "stretch": 1.0, "neck": -4, "look": 0, "hand_n": [0.50, 0.42], "bend_n": 1, "hand_f": [0.56, 0.02], "bend_f": 1, "grip": 0,
		"blade": -34, "reach": 1.0, "foot_n": [-0.40, 0, 6], "foot_f": [0.30, 0, 0], "wind": [-1, 0], "spin": 0, "air": 0},

	"low_stance": {"from": "stance", "hip": [-0.05, -0.62], "lean": 30, "curl": 8, "neck": -8, "look": -4, "hand_n": [-0.55, 0.62], "hand_f": [0.72, 0.42], "blade": 150, "foot_n": [-0.32, 0, 12], "foot_f": [0.32, 0, 0], "wind": [0, 0]},

	# The row: forehand down, backhand up, elbow, knee, kick. Each begins where the last one ended. Hips first, the hand last.
	"r1_wind": {"from": "stance", "hip": [-0.20, -0.82], "lean": -6, "curl": -8, "twist": -1, "neck": 12, "hand_n": [-0.44, -0.52], "hand_f": [0.62, 0.10], "blade": -166, "foot_n": [-0.46, 0, 0], "foot_f": [0.34, -0.05, -14]},
	"r1_mid": {"from": "r1_wind", "hip": [0.06, -0.79], "lean": 8, "curl": 0, "twist": -0.2, "neck": 2, "hand_n": [-0.02, -0.86], "hand_f": [0.20, 0.36], "blade": -122, "foot_n": [-0.46, 0, 12], "foot_f": [0.52, 0, 0], "wind": [-6, 0]},
	"r1_near": {"from": "r1_mid", "hip": [0.16, -0.76], "lean": 18, "curl": 5, "twist": 0.5, "neck": -3, "hand_n": [0.62, -0.66], "hand_f": [-0.10, 0.44], "blade": -62, "foot_n": [-0.46, 0, 24], "foot_f": [0.62, 0, 0], "wind": [-10, 0]},
	"r1_hit": {"from": "r1_mid", "hip": [0.22, -0.74], "lean": 24, "curl": 8, "twist": 1, "neck": -6, "look": -2, "hand_n": [0.97, -0.02], "hand_f": [-0.50, 0.40], "blade": -4, "foot_n": [-0.46, 0, 34], "foot_f": [0.64, 0, 0], "wind": [-12, -4]},
	"r1_end": {"from": "r1_hit", "hip": [0.24, -0.72], "lean": 30, "curl": 14, "twist": 0.9, "hand_n": [0.30, 0.72], "hand_f": [-0.42, 0.50], "blade": 112, "wind": [4, -6]},
	"r2_wind": {"from": "r1_end", "hip": [0.16, -0.70], "lean": 24, "twist": 1, "hand_n": [0.06, 0.70], "blade": 142, "foot_n": [-0.40, 0, 20]},
	"r2_mid": {"from": "r2_wind", "hip": [0.22, -0.74], "lean": 20, "curl": 6, "twist": 0.6, "hand_n": [0.40, 0.72], "blade": 92, "foot_n": [-0.42, 0, 26]},
	"r2_near": {"from": "r2_mid", "hip": [0.28, -0.79], "lean": 12, "curl": 0, "twist": 0, "hand_n": [0.80, 0.36], "blade": 36, "foot_n": [-0.42, 0, 36], "wind": [-8, 3]},
	"r2_hit": {"from": "r2_mid", "hip": [0.30, -0.82], "lean": 8, "curl": -4, "twist": -0.5, "neck": 2, "look": -6, "hand_n": [0.94, -0.18], "hand_f": [0.05, 0.62], "blade": -14, "foot_n": [-0.42, 0, 42], "foot_f": [0.62, 0, 0], "wind": [-10, 6]},
	"r2_end": {"from": "r2_hit", "hip": [0.28, -0.84], "lean": -4, "curl": -8, "twist": -0.2, "neck": 10, "hand_n": [0.18, -0.92], "hand_f": [-0.20, 0.56], "blade": -122, "wind": [3, 8]},
	"r3_wind": {"from": "r2_end", "hip": [0.04, -0.80], "lean": -16, "curl": -12, "twist": -1, "neck": 14, "hand_n": [-0.52, -0.40], "blade": -164, "hand_f": [0.78, 0.0], "bend_f": 1, "foot_n": [-0.42, 0, 10], "foot_f": [0.46, -0.08, -14]},
	"r3_mid": {"from": "r3_wind", "hip": [0.34, -0.77], "lean": 18, "curl": 2, "twist": 0.6, "neck": -8, "hand_n": [0.66, -0.36], "blade": -148, "hand_f": [-0.06, 0.32], "foot_n": [-0.39, 0, 40], "foot_f": [0.66, 0, 0], "wind": [-10, 0]},
	"r3_hit": {"from": "r3_wind", "hip": [0.38, -0.76], "lean": 24, "curl": 6, "twist": 1, "neck": -12, "look": -4, "hand_n": [0.90, -0.26], "bend_n": 1, "blade": -142, "hand_f": [-0.30, 0.40], "foot_n": [-0.40, 0, 44], "foot_f": [0.66, 0, 0], "wind": [-11, -3]},
	"r3_end": {"from": "r3_hit", "hip": [0.38, -0.74], "lean": 28, "curl": 10, "hand_n": [0.62, -0.10], "blade": -156, "wind": [4, -4]},
	"r4_wind": {"from": "r3_end", "hip": [0.20, -0.80], "lean": -8, "curl": -4, "twist": -0.4, "neck": 8, "hand_n": [-0.20, 0.36], "bend_n": 1, "blade": -192, "hand_f": [0.94, -0.12], "bend_f": 1, "foot_n": [-0.16, -0.14, 60], "foot_f": [0.44, 0, 0]},
	"r4_mid": {"from": "r4_wind", "hip": [0.44, -0.97], "lean": -9, "curl": 18, "hand_n": [-0.40, 0.49], "blade": -199, "hand_f": [0.78, 0.18], "foot_n": [0.74, -0.62, 30], "foot_f": [0.36, 0, 28], "wind": [-6, 8]},
	"r4_hit": {"from": "r4_wind", "hip": [0.46, -0.98], "lean": -12, "curl": 20, "twist": 0.6, "neck": 2, "look": 6, "hand_n": [-0.44, 0.50], "blade": -200, "hand_f": [0.74, 0.22], "foot_n": [0.84, -0.60, 26], "foot_f": [0.36, 0, 30], "wind": [-6, 9]},
	"r4_end": {"from": "r4_hit", "hip": [0.36, -0.94], "lean": -10, "foot_n": [0.64, -0.56, 20], "hand_n": [-0.40, 0.52], "blade": -202},
	"r5_wind": {"from": "r4_end", "hip": [0.22, -0.90], "lean": -14, "curl": 10, "twist": 0.9, "hand_n": [-0.46, 0.46], "blade": -206, "hand_f": [0.40, -0.12], "foot_n": [0.46, -0.76, -10], "foot_f": [0.22, 0, 8]},
	"r5_hit": {"from": "r5_wind", "hip": [0.34, -0.93], "lean": -40, "curl": -4, "twist": 1, "stretch": 1.04, "neck": 32, "look": 2, "hand_n": [-0.62, 0.30], "blade": -208, "hand_f": [0.46, -0.30], "foot_n": [1.24, -0.94, -78], "foot_f": [0.16, 0, 30], "wind": [-13, 0]},
	"r5_end": {"from": "r5_hit", "hip": [0.20, -0.86], "lean": -16, "neck": 12, "hand_n": [-0.40, 0.55], "blade": -196, "foot_n": [0.62, -0.42, -20], "foot_f": [0.10, 0, 10]},

	# The red thrust: drawn back beside the ear, the free hand aims, and then everything goes into the point.
	"t_draw": {"from": "stance", "hip": [-0.34, -0.74], "lean": -4, "curl": -6, "twist": -1, "neck": 10, "look": 2, "hand_n": [-0.40, -0.34], "bend_n": -1, "hand_f": [0.92, -0.16], "blade": 0, "foot_n": [-0.66, 0, 0], "foot_f": [0.30, 0, -14], "wind": [-1, 0]},
	"t_mid": {"from": "t_draw", "hip": [0.10, -0.76], "lean": 14, "twist": 0.2, "hand_n": [0.36, -0.40], "bend_n": 1, "hand_f": [0.30, 0.20], "blade": -2, "foot_n": [-0.70, 0, 30], "foot_f": [0.66, -0.06, -8], "wind": [-14, 0]},
	"t_hit": {"from": "t_mid", "hip": [0.32, -0.80], "lean": 14, "curl": 0, "twist": 1, "stretch": 1.06, "neck": -8, "look": -2, "hand_n": [0.92, -0.42], "hand_f": [-0.84, -0.06], "blade": -4, "foot_n": [-0.76, 0, 50], "foot_f": [0.80, 0, 0], "wind": [-18, -4]},

	# Metal on metal: into the blow, not away from it. Once high across, once with the point down.
	"p_high": {"from": "stance", "hip": [0.0, -0.82], "lean": 10, "curl": 4, "twist": 0.6, "neck": -2, "hand_n": [0.42, 0.12], "bend_n": 1, "hand_f": [0.44, 0.22], "grip": 1, "blade": -50, "foot_n": [-0.46, 0, 14], "foot_f": [0.38, 0, 0], "wind": [8, -4]},
	"p_low": {"from": "stance", "hip": [-0.02, -0.74], "lean": 6, "curl": 6, "twist": 0.8, "neck": -10, "look": -8, "hand_n": [0.16, -0.80], "bend_n": 1, "hand_f": [0.50, -0.62], "blade": -12, "foot_n": [-0.48, 0, 16], "foot_f": [0.40, 0, 0], "wind": [8, -4]},
	"cross": {"from": "stance", "hip": [0.08, -0.78], "lean": 14, "curl": 6, "twist": 0.8, "neck": -4, "look": -2, "hand_n": [0.44, 0.06], "hand_f": [0.44, 0.16], "grip": 1, "blade": -50, "foot_n": [-0.46, 0, 30], "foot_f": [0.50, 0, 0], "wind": [-9, -4]},
	"sprung": {"from": "stance", "hip": [-0.10, -0.88], "lean": -18, "curl": -14, "twist": -0.8, "neck": 16, "look": 6, "hand_n": [0.02, -0.90], "hand_f": [0.72, 0.36], "blade": -146, "foot_n": [-0.42, 0, 0], "foot_f": [0.34, -0.06, -26], "wind": [14, -4]},

	# On the spot: under it, over it, aside.
	"s_under": {"from": "stance", "hip": [-0.24, -0.50], "lean": 50, "curl": 22, "twist": 0.4, "neck": -34, "look": -18, "hand_n": [0.20, 0.66], "hand_f": [0.44, 0.42], "blade": -6, "foot_n": [-0.46, 0, 26], "foot_f": [0.40, 0, 0], "wind": [2, -14]},
	"s_over": {"from": "stance", "hip": [0.04, -1.46], "lean": 18, "curl": 20, "neck": -6, "look": 10, "hand_n": [-0.30, 0.30], "hand_f": [0.74, -0.24], "blade": -10, "foot_n": [-0.18, -0.98, 40], "foot_f": [0.30, -1.04, 10], "wind": [0, 12], "air": 1},
	"s_aside": {"from": "stance", "hip": [-0.06, -0.54], "lean": -72, "curl": -14, "twist": -0.4, "neck": 48, "look": 6, "hand_n": [0.30, 0.86], "hand_f": [-0.10, 0.80], "blade": 24, "foot_n": [-0.44, 0, 0], "foot_f": [0.48, 0, -10], "wind": [-4, -8]},

	# Hit: where it lands gives way first, the rest comes late.
	"h_head": {"from": "stance", "hip": [-0.08, -0.86], "lean": -12, "curl": -10, "twist": -0.8, "neck": -36, "look": -30, "hand_n": [-0.24, 0.72], "hand_f": [0.30, 0.56], "blade": 64, "foot_n": [-0.42, 0, 0], "foot_f": [0.28, 0, -12], "wind": [16, -4]},
	"h_chin": {"from": "stance", "hip": [0.02, -0.98], "lean": -30, "curl": -26, "twist": 0.6, "neck": -44, "look": -60, "hand_n": [-0.70, 0.30], "hand_f": [-0.60, 0.10], "blade": 150, "foot_n": [-0.36, 0, 24], "foot_f": [0.30, -0.10, 40], "wind": [10, 12]},
	"h_turn": {"from": "stance", "hip": [-0.20, -0.82], "lean": 16, "curl": 16, "twist": -1, "neck": 2, "look": 14, "hand_n": [-0.62, 0.40], "hand_f": [0.72, 0.30], "blade": 150, "foot_n": [-0.46, 0, 0], "foot_f": [0.24, 0, -12], "wind": [18, -4]},
	"h_body": {"from": "stance", "hip": [-0.28, -0.80], "lean": 38, "curl": 30, "twist": 0, "neck": 6, "look": 12, "hand_n": [0.30, 0.70], "hand_f": [0.66, 0.36], "blade": 96, "foot_n": [-0.46, 0, 0], "foot_f": [0.22, 0, -14], "wind": [14, 2]},
	"h_leg": {"from": "stance", "hip": [-0.04, -0.62], "lean": 26, "curl": 14, "twist": 0.6, "neck": -16, "hand_n": [0.60, 0.50], "hand_f": [0.70, 0.40], "blade": 34, "foot_n": [-0.44, 0, 10], "foot_f": [0.16, -0.04, 56], "wind": [8, -10]},
	"h_great": {"from": "stance", "hip": [-0.16, -0.90], "lean": -34, "curl": -20, "twist": -0.8, "neck": -20, "look": -24, "hand_n": [0.62, -0.40], "bend_n": -1, "hand_f": [0.80, -0.36], "bend_f": -1, "blade": -40, "foot_n": [-0.44, 0, 0], "foot_f": [0.42, -0.20, -30], "wind": [18, 0]},
	"weak": {"from": "stance", "hip": [-0.10, -0.76], "lean": 26, "curl": 24, "twist": -0.3, "neck": 24, "look": 34, "hand_n": [0.16, 0.985], "hand_f": [0.10, 0.44], "bend_f": -1, "blade": 74, "foot_n": [-0.42, 0, 8], "foot_f": [0.34, 0, 0], "wind": [0, 0]},
	"on_knees": {"from": "stance", "hip": [-0.02, -0.46], "lean": 20, "curl": 22, "twist": 0, "neck": 24, "look": 34, "hand_n": [-0.50, 0.70], "hand_f": [0.04, 0.96], "blade": 168, "foot_n": [-0.50, 0, 78], "foot_f": [-0.34, 0, 78], "wind": [0, -10]},
	"on_face": {"from": "on_knees", "hip": [-0.02, -0.17], "lean": 88, "curl": 2, "neck": -4, "look": 0, "hand_n": [-0.97, -0.14], "hand_f": [-0.66, -0.50], "blade": 178, "foot_n": [-0.98, -0.06, 86], "foot_f": [-0.90, -0.02, 86], "wind": [0, 0], "air": 1},

	# Through him: low, long, and then he stands there with his back to it.
	"x_mid": {"from": "t_mid", "hip": [0.30, -0.60], "lean": 46, "curl": 0, "twist": 0.8, "neck": -30, "hand_n": [0.92, 0.10], "hand_f": [-0.60, 0.10], "blade": -6, "foot_n": [-1.00, -0.10, 70], "foot_f": [0.90, 0, 0], "wind": [-22, -4]},
	"x_end": {"from": "x_mid", "hip": [0.10, -0.58], "lean": 24, "curl": 8, "twist": 1, "neck": -8, "look": 8, "hand_n": [0.90, -0.30], "hand_f": [-0.70, 0.36], "blade": -36, "foot_n": [-0.70, 0, 40], "foot_f": [0.66, 0, 0], "wind": [10, -10]},
	"x_stand": {"from": "stance", "hip": [0, -0.95], "lean": 2, "curl": 4, "neck": 10, "look": 14, "hand_n": [0.36, 0.90], "hand_f": [-0.20, 0.92], "blade": 58, "foot_n": [-0.26, 0, 0], "foot_f": [0.24, 0, 0], "wind": [-3, 0]},
	"d_up": {"from": "stance", "hip": [0.04, -0.98], "lean": -8, "curl": -10, "twist": 0.4, "neck": 16, "look": 24, "hand_n": [0.46, -0.88], "hand_f": [0.36, -0.80], "bend_f": -1, "grip": 1, "blade": 84, "foot_n": [-0.34, 0, 20], "foot_f": [0.34, 0, 0], "wind": [0, 6]},
	"d_in": {"from": "stance", "hip": [0.16, -0.62], "lean": 30, "curl": 18, "twist": 0.6, "neck": 4, "look": 26, "hand_n": [0.86, 0.20], "hand_f": [0.74, 0.22], "grip": 1, "blade": 84, "foot_n": [-0.52, 0, 34], "foot_f": [0.46, 0, 0], "wind": [0, -16]},
}

const ALL: Dictionary = {
	"on_guard": {"phases": {"loop": 64}, "pictures": 10, "keys": [[0.0, "stance"]], "tracks": {
		"hip": [[0.0, [-0.09, -0.85]], [0.25, [-0.06, -0.88]], [0.5, [-0.03, -0.85]], [0.75, [-0.06, -0.875]]],
		"lean": [[0.0, 9.0], [0.3, 6.0], [0.7, 9.0]], "stretch": [[0.0, 0.98], [0.3, 1.03], [0.7, 0.99]],
		"hand_n": [[0.0, [0.50, 0.44]], [0.35, [0.53, 0.37]], [0.8, [0.48, 0.45]]], "hand_f": [[0.1, [0.56, 0.04]], [0.5, [0.60, -0.04]], [0.9, [0.55, 0.05]]],
		"blade": [[0.05, -33.0], [0.45, -38.0], [0.9, -32.0]], "wind": [[0.0, [-0.8, 0]], [0.45, [-2.6, -0.4]], [0.80, [-0.6, 0]]]}},
	"row_1": {"phases": {"startup": 5, "active": 2, "recovery": 15}, "keys": [[-1, "stance"], [1.6, "r1_wind", {"ease": "out", "hold": 0.3}], [3, "r1_mid", "linear"], [4, "r1_near", "linear"], [5, "r1_hit", {"ease": "linear", "hold": 1.4}], [8, "r1_end", {"ease": "out", "hold": 5}], [21, "stance", "both"]]},
	"row_2": {"phases": {"startup": 5, "active": 2, "recovery": 15}, "blown": [4, -6], "keys": [[-1, "r1_end"], [1.6, "r2_wind", {"ease": "out", "hold": 0.3}], [3, "r2_mid", "linear"], [4, "r2_near", "linear"], [5, "r2_hit", {"ease": "linear", "hold": 1.4}], [8, "r2_end", {"ease": "out", "hold": 5}], [21, "stance", "both"]]},
	"row_3": {"phases": {"startup": 5, "active": 3, "recovery": 15}, "blown": [3, 8], "keys": [[-1, "r2_end"], [1.8, "r3_wind", {"ease": "out", "hold": 0.6}], [4, "r3_mid", "in"], [5, "r3_hit", {"ease": "linear", "hold": 2.6}], [9, "r3_end", {"ease": "out", "hold": 4}], [22, "stance", "both"]]},
	"row_4": {"phases": {"startup": 6, "active": 3, "recovery": 15}, "blown": [4, -4], "keys": [[-1, "r3_end"], [2.4, "r4_wind", {"ease": "out", "hold": 0.6}], [5, "r4_mid", "in"], [6, "r4_hit", {"ease": "linear", "hold": 2.6}], [10, "r4_end", {"ease": "out", "hold": 3}], [23, "stance", "both"]]},
	"row_5": {"phases": {"startup": 6, "active": 3, "recovery": 26}, "blown": [-3, 4], "keys": [[-1, "r4_end"], [3, "r5_wind", {"ease": "out", "hold": 1}], [6, "r5_hit", {"ease": "in", "hold": 5}], [16, "r5_end", "both"], [25, {"from": "stance", "hip": [-0.02, -0.80], "lean": 14}, "both"], [34, "stance", "both"]]},
	# These two are sword_3 and sword_up of kit/draw, out of this stance and back into it.
	"great": {"phases": {"startup": 6, "active": 5, "recovery": 17}, "blown": [2, 4], "keys": [
		[-1, {"from": "stance", "hand_n": [-0.24, -0.92], "blade": -150}], [0.6, {"hip": [-0.06, -0.74], "lean": 14, "curl": 8, "neck": -6, "hand_n": [-0.30, -0.80], "blade": -172, "foot_n": [-0.34, 0, 0], "foot_f": [0.30, 0, 0]}, "out"],
		[3.2, {"hip": [-0.10, -1.12], "lean": -18, "curl": -26, "twist": -0.6, "stretch": 1.08, "neck": 26, "look": 10, "hand_n": [-0.30, -0.94], "hand_f": [-0.2, -0.9], "bend_f": -1, "grip": 1, "blade": -208,
			"foot_n": [-0.44, -0.20, 60], "foot_f": [0.30, -0.46, 0], "wind": [-2, 8], "air": 1}, {"ease": "out", "hold": 1.4}],
		[6, {"hip": [0.24, -0.68], "lean": 44, "curl": 14, "twist": 1, "stretch": 1.04, "neck": -10, "look": 2, "hand_n": [0.92, 0.34], "hand_f": [0.8, 0.4], "bend_f": 1, "grip": 1, "blade": 20,
			"foot_n": [-0.64, 0, 44], "foot_f": [0.84, 0, 0], "wind": [-8, -14], "air": 0}, {"ease": "linear", "hold": 2.6}],
		[10.4, {"hip": [0.24, -0.56], "lean": 56, "curl": 16, "neck": -22, "hand_n": [0.80, 0.60], "blade": 36, "foot_n": [-0.64, 0, 50], "wind": [-4, -12]}, {"ease": "out", "hold": 6.6, "drift": 0.12}],
		[22, {"from": "low_stance", "hip": [0.04, -0.80], "lean": 26, "hand_n": [0.46, 0.82], "hand_f": [0.0, 0.8], "blade": 52, "foot_n": [-0.40, 0, 16], "foot_f": [0.50, 0, 0]}, "both"], [27, "stance", "out"]]},
	"rising_cut": {"phases": {"startup": 4, "active": 7, "recovery": 14}, "keys": [
		[-1, "stance"], [1.6, {"hip": [-0.06, -0.62], "lean": 44, "curl": 10, "twist": -1, "neck": -24, "look": -22, "hand_n": [-0.70, 0.66], "hand_f": [0.50, 0.56], "grip": 0, "blade": 164, "foot_n": [-0.42, 0, 10], "foot_f": [0.36, 0, 0], "wind": [-2, -2]}, {"ease": "out", "hold": 1}],
		[4, {"hip": [0.10, -0.96], "lean": 0, "curl": -10, "twist": 1, "stretch": 1.06, "neck": 0, "look": -20, "hand_n": [0.82, -0.52], "hand_f": [-0.60, 0.62], "bend_f": 1, "blade": -44, "foot_n": [-0.42, 0, 40], "foot_f": [0.36, 0, 0], "wind": [-6, 16]}, {"ease": "linear", "hold": 0.8}],
		[7, {"hip": [0.12, -1.10], "lean": -8, "curl": -14, "stretch": 1.14, "neck": 2, "look": -32, "hand_n": [0.16, -0.985], "hand_f": [-0.50, 0.80], "blade": -94, "foot_n": [-0.36, -0.02, 66], "foot_f": [0.32, 0, 52], "wind": [-2, 14]}, {"ease": "out", "hold": 5}],
		[17, {"hip": [0.02, -0.90], "lean": 2, "curl": 0, "stretch": 1.0, "neck": 0, "look": -6, "hand_n": [0.72, -0.40], "hand_f": [-0.40, 0.70], "blade": -40, "foot_n": [-0.30, 0, 14], "foot_f": [0.28, 0, 0], "wind": [0, 0]}, "both"], [24, "stance", "out"]]},
	"thrust": {"phases": {"startup": 28, "active": 4, "recovery": 32}, "pictures": 22, "keys": [[-1, "stance"], [9, "t_draw", {"ease": "out", "hold": 15, "drift": 0.10}], [26.5, "t_mid", "in"], [28, "t_hit", {"ease": "linear", "hold": 4}], [40, {"from": "low_stance", "hip": [-0.02, -0.78], "hand_n": [0.20, 0.50], "blade": -10}, "both"], [63, "stance", "both"]]},
	"pass": {"phases": {"active": 68}, "pictures": 16, "blown": [-18, 0], "keys": [[-1, "t_mid"], [2, "x_mid", {"ease": "linear", "hold": 2}], [8, "x_end", {"ease": "out", "hold": 26, "drift": 0.08}], [52, "x_stand", {"ease": "both", "hold": 6}], [67, "stance", "both"]]},
	"repel_a": {"phases": {"stun": 12}, "pictures": 7, "blown": [6, -2], "keys": [[-1, "stance"], [0, "p_high"], [4, {"from": "p_high", "hip": [0.10, -0.82], "hand_n": [0.70, -0.10], "blade": -26, "lean": 14}, "out"], [11, "stance", "both"]]},
	"repel_b": {"phases": {"stun": 12}, "pictures": 7, "blown": [6, -2], "keys": [[-1, "stance"], [0, "p_low"], [4, {"from": "p_low", "hip": [0.06, -0.80], "hand_n": [0.40, -0.80], "blade": -40}, "out"], [11, "stance", "both"]]},
	"clash": {"phases": {"active": 4}, "pictures": 2, "blown": [-9, -4], "keys": [[-1, "r1_near"], [0, "cross"], [3, {"from": "cross", "hip": [0.04, -0.79], "blade": -56}]]},
	"recoil": {"phases": {"active": 16}, "whole": true, "pictures": 9, "blown": [12, -4], "keys": [[-1, "cross"], [0.6, {"from": "cross", "hip": [0.0, -0.84], "lean": -2, "hand_n": [0.40, -0.60], "blade": -96}, "linear"], [2.6, "sprung", {"ease": "out", "hold": 3}], [15, "stance", "both"]]},
	"sway_under": {"phases": {"active": 24}, "whole": true, "pictures": 12, "keys": [[-1, "stance"], [3.5, "s_under", {"ease": "out", "hold": 5}], [13, {"from": "s_under", "hip": [-0.10, -0.60], "lean": 36}, "both"], [23, "stance", "both"]]},
	"sway_over": {"phases": {"active": 24}, "whole": true, "pictures": {"active": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15, 18, 21, 23]}, "keys": [[-1, "stance"], [1.2, "low_stance", "out"], [3, {"from": "s_over", "hip": [0.02, -1.14], "foot_n": [-0.30, -0.30, 60], "foot_f": [0.20, -0.44, 20]}, "in"], [6, "s_over", "out"], [7.5, "s_over"], [10, {"from": "s_over", "hip": [0.04, -1.22], "foot_n": [-0.24, -0.52, 30], "foot_f": [0.32, -0.46, -4]}, "in"], [12, {"from": "low_stance", "hand_n": [0.40, 0.60], "blade": 0}, "in"], [23, "stance", "both"]]},
	"sway_aside": {"phases": {"active": 24}, "whole": true, "pictures": {"active": [0, 1, 2, 3, 4, 6, 9, 13, 16, 18, 19, 20, 21, 23]}, "keys": [[-1, "stance"], [1.6, {"from": "s_aside", "hip": [-0.10, -0.72], "lean": -30, "neck": 24, "hand_n": [0.42, 0.66]}, "linear"], [4, "s_aside", {"ease": "out", "hold": 12, "drift": 0.06}], [23, "stance", "both"]]},
	"hurt_high": {"phases": {"stun": 18}, "pictures": 9, "blown": [8, -2], "keys": [[-1, "stance"], [0, "h_head"], [3, {"from": "h_head", "hip": [-0.14, -0.84], "lean": -20, "neck": -28}, {"ease": "out", "hold": 3}], [17, "stance", "both"]]},
	"hurt_chin": {"phases": {"stun": 18}, "pictures": 7, "blown": [6, 6], "keys": [[-1, "stance"], [0, "h_chin"], [3, {"from": "h_chin", "hip": [-0.10, -0.92], "lean": -30}, {"ease": "out", "hold": 3}], [17, "stance", "both"]]},
	"hurt_turn": {"phases": {"stun": 18}, "pictures": 7, "blown": [10, -2], "keys": [[-1, "stance"], [0, "h_turn"], [3, {"from": "h_turn", "hip": [-0.26, -0.79], "lean": 24}, {"ease": "out", "hold": 3}], [17, "stance", "both"]]},
	"sink": {"phases": {"stun": 34}, "pictures": 13, "keys": [[-1, "weak"], [12, "on_knees", {"ease": "in", "hold": 8, "drift": 0.1}], [31, "on_face", "in"], [33, "on_face"]]},
	"pin": {"phases": {"startup": 14, "active": 24, "recovery": 24}, "pictures": 14, "keys": [[-1, "stance"], [7, "d_up", {"ease": "out", "hold": 5, "drift": 0.1}], [14, "d_in", {"ease": "in", "hold": 24}], [46, "x_stand", "both"], [61, "x_stand"]]},
	"hurt_mid": {"phases": {"stun": 18}, "pictures": 9, "blown": [8, 0], "keys": [[-1, "stance"], [0, "h_body"], [3, {"from": "h_body", "hip": [-0.34, -0.76], "lean": 46}, {"ease": "out", "hold": 3}], [17, "stance", "both"]]},
	"hurt_low": {"phases": {"stun": 18}, "pictures": 9, "blown": [4, -4], "keys": [[-1, "stance"], [0, "h_leg"], [3, {"from": "h_leg", "hip": [0.0, -0.52], "lean": 34}, {"ease": "out", "hold": 3}], [17, "stance", "both"]]},
	"hurt_great": {"phases": {"stun": 26}, "pictures": 12, "blown": [12, 0], "keys": [[-1, "stance"], [0, "h_great"], [4, {"from": "h_great", "hip": [-0.24, -0.86], "lean": -42}, {"ease": "out", "hold": 4}], [14, {"from": "h_body", "hip": [-0.30, -0.72], "lean": 24}, "both"], [25, "stance", "both"]]},
	"stagger": {"phases": {"loop": 42}, "pictures": 10, "keys": [[0.0, "weak"]], "tracks": {
		"hip": [[0.0, [-0.18, -0.74]], [0.25, [-0.08, -0.78]], [0.5, [0.04, -0.73]], [0.75, [-0.06, -0.77]]], "lean": [[0.0, 14.0], [0.5, 32.0]], "neck": [[0.1, 14.0], [0.6, 34.0]],
		"hand_n": [[0.05, [0.26, 0.96]], [0.55, [0.06, 0.99]]], "blade": [[0.1, 66.0], [0.6, 84.0]], "wind": [[0.0, [3, 0]], [0.5, [-4, 0]]]}},
	"block_high": {"phases": {"loop": 40}, "pictures": 3, "keys": [[0.0, "guard"], [0.5, {"from": "guard", "hip": [-0.12, -0.85], "blade": -70}], [1.0, "guard"]]},
	"block_low": {"phases": {"loop": 40}, "pictures": 3, "keys": [[0.0, "guard_low"], [0.5, {"from": "guard_low", "hip": [-0.10, -0.59], "blade": -56}], [1.0, "guard_low"]]},
	# Small steps, never crossed: the far foot goes, the near one follows.
	"walk_f": {"phases": {"loop": 28}, "keys": [
		[0.0, {"from": "stance", "hip": [-0.06, -0.85], "foot_f": [0.34, 0, 0], "foot_n": [-0.20, 0, 0]}],
		[0.25, {"from": "stance", "hip": [-0.02, -0.88], "foot_f": [0.20, 0, 0], "foot_n": [-0.34, 0, 24], "blade": -36}],
		[0.5, {"from": "stance", "hip": [-0.04, -0.85], "foot_f": [0.06, 0, 0], "foot_n": [-0.30, -0.08, 20], "blade": -32}],
		[0.75, {"from": "stance", "hip": [-0.04, -0.88], "foot_f": [0.20, -0.09, -8], "foot_n": [-0.10, 0, 0], "blade": -37}],
		[1.0, {"from": "stance", "hip": [-0.06, -0.85], "foot_f": [0.34, 0, 0], "foot_n": [-0.20, 0, 0]}]]},
	"low_cut": {"phases": {"startup": 7, "active": 3, "recovery": 13}, "pictures": 13, "keys": [[-1, "low_stance"], [3, "low_wind", {"ease": "out", "hold": 2}], [7, "low_hit", {"ease": "in", "hold": 2}], [12, "low_end", "out"], [22, "low_stance", "both"]]},
	"throw": {"phases": {"startup": 5, "active": 20, "recovery": 24}, "pictures": 16, "keys": [[-1, "stance"], [5, "grab", {"ease": "in", "hold": 3}], [15, "pull", "both"], [23, "cast", {"ease": "in", "hold": 8}], [48, "stance", "both"]]},
	"launched": {"phases": {"stun": 24}, "pictures": 8, "keys": [[-1, "stance"], [3, "struck", "out"], [23, "thrown", "both"]]},
	"knockdown": {"phases": {"stun": 40}, "pictures": 12, "keys": [[-1, "thrown"], [10, "on_back", "in"], [17, "bounced", "out"], [26, "on_back", "in"], [39, "on_back"]]},
	"lie": {"phases": {"loop": 60}, "pictures": 3, "keys": [[0.0, "on_back"], [0.5, {"from": "on_back", "curl": 2}], [1.0, "on_back"]]},
	"get_up": {"phases": {"startup": 8, "active": 8, "recovery": 8}, "pictures": 10, "keys": [[-1, "on_back"], [9, {"from": "kneeling", "hip": [-0.16, -0.40], "lean": 10}, "both"], [15, "low_stance", "both"], [23, "stance", "both"]]},
	"backdash": {"phases": {"startup": 5, "active": 12, "recovery": 5}, "pictures": 8, "keys": [[-1, "stance"], [4, {"from": "low_stance", "hip": [-0.02, -0.78], "lean": 8}, "out"], [10, "back_step", "out"], [21, "stance", "both"]]},
	"raise": {"phases": {"active": 26}, "whole": true, "pictures": 12, "keys": [[-1, "x_stand"], [6, {"from": "x_stand", "hand_n": [0.30, 0.92], "blade": 66}, "both"], [25, "up_high", "both"]]},
	"win": {"phases": {"loop": 90}, "pictures": 8, "keys": [[0.0, {"from": "up_high", "wind": [-7, -2]}], [0.3, {"from": "up_high", "hip": [0, -0.95], "hand_n": [0.34, -0.90], "blade": -78, "wind": [-3, 3]}], [0.65, {"from": "up_high", "hip": [0, -0.96], "wind": [-9, 1]}], [1.0, {"from": "up_high", "wind": [-7, -2]}]]},
	# Out of moves.gd, as in the other games:
	"wheel_kick": GameMoves.ALL.wheel_kick,
	"leg_sweep": GameMoves.ALL.leg_sweep,
	"shove": GameMoves.ALL.shove,
	"draw_cut": GameMoves.ALL.draw_cut,
}

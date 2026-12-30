extends RefCounted
## THE LOOK OF THE KETTLE: a cook inside a copper kettle, the lid for a hat, a long spout before him. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/foe_body.gd out=res://art/foe). Its moves: foe_moves.gd. The others: flyer_body.gd, stove_body.gd, boiler_body.gd.

const BODY: Dictionary = {
	"moves": GameFoeMoves.KETTLE, "poses": DrwFoeMoves.POSES,
	"line": "#140c1e",                  # round everything: dark, but never black
	"touch": "#fffaf0",                 # a few white touches beside that line, where the light falls
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 8.5, "shin": 8.0,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 9.0, "lower": 8.5,      # the two parts of an arm
		"neck": [0.6, -23.0], "shoulder_n": [-9.0, -17.0], "shoulder_f": [11.0, -17.0],      # how long the trunk is (the second number of neck), and how broad
		"head": 8.2, "head_size": 1.0,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"ankle": 3.5, "hip_n": [-6.0, 0.0], "hip_f": [6.0, -0.4],      # hips, soles, the far fist on the weapon
		"reach": 10.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"sash": ["#1a3440", "#2f6a70", "#58a89c", "#a0dcc0", "#ecffe4"],       # scarf
		"hair": ["#3a1418", "#7c2c20", "#c85a24", "#f69a3c", "#ffdc88"],       # hair
		"skin": ["#a45a4c", "#cc8464", "#eeb088", "#ffd2a6", "#ffe8cc"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"copper": ["#2c0f22", "#6e2634", "#b4503a", "#e88a4c", "#ffd08a"],       # kettle, lid, bands
		"glow": ["#7a2c1c", "#e06a24", "#ffc23c", "#fff4a0", "#ffffff"],       # what burns inside
		"iron": ["#0c1024", "#28324c", "#4c627c", "#86a4b0", "#dcf0e8"]},       # iron: bucket, hoops, handle, pipes
	"order": ["thigh_f", "foot_f", "shin_f", "upper_f", "lower_f", "hand_f", "handle", "spout", "belly", "rim", "door",      # back to front
		"hair_b", "collar", "head", "eyes", "helm", "thigh_n", "foot_n", "shin_n", "upper_n", "lower_n", "hand_n"],
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"groups": {
		"upper": {"on": "upper", "parts": [{"ramp": "sash", "limb": [3.2, 2.8, 0.4], "round": 2.6}]},
		"lower": {"on": "lower", "parts": [{"ramp": "sash", "limb": [2.8, 3.0, 0], "round": 2.4}]},
		"hand": {"on": "hand", "parts": [{"ramp": "iron", "round": 2.4, "shape": [[-3.0, -2.8], [2.4, -3.2], [4.4, -0.8], [3.4, 2.8], [-2.8, 2.8]], "lift": 0.1}]},
		"thigh": {"on": "thigh", "parts": [{"limb": [4.2, 3.8, 0.0], "ramp": "iron", "round": 3.0}]},
		"foot": {"on": "foot", "parts": [{"ramp": "iron", "round": 2.8, "shape": [[-5.0, -2.4], [3.6, -3.2], [8.0, -0.6], [8.6, 3.2], [-5.2, 3.2]]}]},
		"shin": {"on": "shin", "parts": [{"limb": [3.8, 4.0, 0.0], "ramp": "iron", "round": 3.4}]},
		"collar": {"on": "trunk", "parts": [{"ramp": "sash", "round": 2.8, "shape": [[-5.0, -18.0], [-2.4, -19.2], [1.0, -17.4], [4.8, -18.4], [6.2, -16.0], [4.6, -13.4], [0.6, -12.4], [-4.0, -13.2], [-5.8, -15.4]], "lift": 0.06, "folds": [[[[-3.8, -15.8], [1.0, -14.4], [5.2, -15.6]], 0.5, -0.4]]}]},
		# hair behind the head
		"hair_b": {"on": "head", "parts": [{"ramp": "hair", "round": 3.8, "shape": [[3, -9.6], [-6, -10], [-10.4, -5], [-11.2, 1.4], [-9.8, 6.6], [-4.0, 7.6], [0, 6.0], [1, 2]], "lift": -0.3}]},
		# face, ear, then the hair strand by strand: each a part of its own, so that a dark line lies between them
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 3.0, "shape": [[-4.6, -4.4], [7.4, -4.6], [8.0, 0.4], [7.9, 3.4], [7.0, 5.6], [5.4, 6.9], [2.0, 7.0], [-0.6, 6.2], [-3.0, 4.4], [-4.4, 2.0]], "lift": 0.5, "folds": [[[[-2, -2.0], [7.6, -2.2]], 0.9, -0.34]]},
			{"ramp": "skin", "round": 1.6, "shape": [[-4.4, 0.0], [-2.2, -0.4], [-1.9, 2.4], [-3.4, 3.4], [-4.6, 2.0]], "lift": 0.1},
			{"ramp": "hair", "round": 2.4, "shape": [[4.8, -9.8], [9.0, -7.0], [10.4, -2.0], [10.2, 3.0], [8.6, 5.4], [7.8, 1.6], [7.2, -2.0], [5.0, -5.4]], "lift": 0.08},
			{"ramp": "hair", "round": 3.4, "shape": [[-1.6, -11.0], [-7.4, -9.8], [-10.8, -5.0], [-11.0, 1.0], [-10.0, 5.6], [-7.4, 6.8], [-4.6, 6.2], [-3.4, 2.0], [-3.0, -5]], "folds": [[[[-6.0, -8.0], [-7.6, 4.0]], 0.4, -0.5]]},
			{"ramp": "hair", "round": 2.8, "shape": [[1.0, -11.2], [6.2, -9.4], [8.4, -4.6], [7.6, -1.6], [4.6, -2.2], [2.6, -2.4], [2.2, -5]], "lift": 0.08},
			{"ramp": "hair", "round": 3.2, "shape": [[3.2, -11.0], [0.6, -11.8], [-3.8, -11.4], [-6.2, -8.0], [-4.6, -3.6], [-3.2, -0.8], [-1.0, -2.0], [0.2, -1.6], [2.8, -2.4], [3.2, -5.0], [2.6, -8.0]], "lift": 0.04},
			{"ramp": "hair", "flat": 0.95, "seam": false, "need": 0.4, "shape": [[-6.6, -6.6], [-3.8, -8.0], [-0.4, -7.4], [3.0, -8.0], [6.4, -6.4], [3.2, -6.6], [-0.2, -5.8], [-3.8, -6.6]]}]},
		# painted over the hair, or the fringe swallows them. Letters are single px: L lash, w white, D I i the eye from dark to light, h its spark, n nose, m mouth, b blush
		"eyes": {"on": "head", "parts": [
			{"stamp": ["LL..", ".LLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#5a1c08", "I": "#e0641c", "i": "#ffc23c", "h": "#ffffff"}},
			{"stamp": [".LL", "LL.", "wD.", "wI.", ".i."], "at": [4.9, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#5a1c08", "I": "#e0641c", "i": "#ffc23c", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}}]},
		# armour, and what cooks in it
		"belly": {"on": "trunk", "parts": [{"folds": [[[[-9.0, -19.9], [-12.6, -9.1], [-9.0, 1.0]], 0.5, -0.4]], "ramp": "copper", "round": 11.7, "shape": [[-9.9, -22.0], [0.0, -23.5], [9.9, -22.0], [15.3, -17.0], [18.0, -9.8], [16.2, -2.6], [9.9, 3.6], [0.0, 4.9], [-9.9, 3.6], [-16.2, -2.6], [-18.0, -9.8], [-15.3, -17.0]]}]},
		"spout": {"on": "trunk", "parts": [
			{"ramp": "copper", "round": 4.1, "shape": [[9.0, -16.3], [16.2, -15.6], [20.7, -19.9], [22.5, -24.9], [29.3, -27.5], [30.2, -24.6], [27.9, -21.8], [27.0, -14.1], [20.7, -6.2], [9.0, -3.3]]},
			{"flat": 0.6, "ramp": "glow", "shape": [[28.3, -27.4], [31.0, -28.1], [31.9, -24.8], [29.5, -24.1]]}]},
		"handle": {"on": "trunk", "parts": [{"ramp": "iron", "round": 2.3, "shape": [[-12.6, -7.6], [-21.6, -9.1], [-26.1, -16.3], [-24.3, -24.2], [-16.2, -29.2], [-5.4, -28.5], [-5.4, -25.4], [-14.4, -25.6], [-19.8, -22.0], [-21.6, -16.3], [-18.0, -12.2], [-11.7, -11.2]]}]},
		"rim": {"on": "trunk", "parts": [
			{"ramp": "iron", "round": 2.7, "shape": [[-11.2, -23.0], [0.0, -24.6], [11.2, -23.0], [11.7, -20.9], [0.0, -22.3], [-11.7, -20.9]]},
			{"ramp": "iron", "round": 2.7, "shape": [[-12.6, 1.0], [0.0, 2.7], [12.6, 1.0], [9.9, 4.3], [0.0, 5.8], [-9.9, 4.3]]}]},
		"door": {"on": "trunk", "parts": [
			{"ramp": "glow", "flat": 0.3, "seam": false, "shape": [[2.0, -13.0], [6.4, -11.4], [10.4, -13.2], [14.0, -11.6], [13.4, -6.6], [8.4, -4.6], [3.6, -6.8]]},
			{"ramp": "glow", "flat": 0.85, "seam": false, "shape": [[5.0, -7.4], [6.4, -10.4], [8.2, -8.6], [10.2, -11.0], [11.4, -7.6], [8.4, -6.0]]}]},
		# what sits on the head and flies off when it is hit: "fly"
		"helm": {"on": "head", "parts": [
			{"ramp": "copper", "round": 4.6, "shape": [[-11.4, -6.6], [-8.0, -12.2], [0.2, -14.2], [8.4, -12.4], [11.8, -7.4], [0.2, -4.6]], "fly": [-8, -26, -170]},
			{"ramp": "iron", "round": 2.4, "shapes": [{"circle": [0.2, -16.4, 2.8]}], "fly": [-8, -26, -170]}]}}}

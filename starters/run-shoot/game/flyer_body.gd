extends RefCounted
## THE LOOK OF THE ONE THAT FLIES: a tea fairy in half a tea egg, with two spoons for wings. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/flyer_body.gd out=res://art/flyer). Its moves: foe_moves.gd.

const BODY: Dictionary = {
	"moves": GameFoeMoves.WINGS, "poses": DrwFoeMoves.POSES,
	"line": "#0e0c24",                  # round everything: dark, but never black
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 6.5, "shin": 6.0,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 12.0, "lower": 12.0,      # the two parts of an arm
		"neck": [0.4, -12.0], "shoulder_n": [-4.6, -8.0], "shoulder_f": [4.8, -8.0],      # how long the trunk is (the second number of neck), and how broad
		"head": 7.6, "head_size": 0.94,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"hip_n": [-2.0, 0.0], "hip_f": [2.2, -0.3],      # hips, soles, the far fist on the weapon
		"reach": 8.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"hair": ["#2a1c4c", "#5c4690", "#9c80d0", "#d8c4f4", "#ffffff"],       # hair
		"skin": ["#b4685c", "#dc9678", "#f6c2a0", "#ffdfc2", "#fff0e0"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"legs": ["#141030", "#443a78", "#7a6cb4", "#b8b0e0", "#f4f0ff"],       # trousers or stockings
		"glow": ["#7a2c1c", "#e06a24", "#ffc23c", "#fff4a0", "#ffffff"],       # what burns inside
		"iron": ["#0c1024", "#28324c", "#4c627c", "#86a4b0", "#dcf0e8"],       # iron: bucket, hoops, handle, pipes
		"tin": ["#141030", "#443a78", "#7a6cb4", "#b8b0e0", "#f4f0ff"]},       # the egg
	"order": ["mane", "upper_f", "lower_f", "hand_f", "hair_b", "thigh_f", "foot_f", "shin_f", "thigh_n",      # back to front
		"foot_n", "shin_n", "egg", "holes", "head", "eyes", "helm", "upper_n", "lower_n", "hand_n"],
	# What flies behind by itself: where it hangs, how long, in how many pieces.
	"cloth": {
		"mane": {"on": "head", "at": [-8.4, -5.0], "long": 20.0, "pieces": 3, "weight": 1.2, "out": [-0.9, 0.7], "stiff": 0.2}},
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"groups": {
		# long hair that flies
		"mane": {"on": "mane", "parts": [{"ramp": "hair", "ribbon": [1.6, 3.8, 3.4, 0.6], "round": 3.0, "lift": 0.05, "folds": [[0.3, -0.4]]}]},
		"upper": {"on": "upper", "parts": [{"limb": [1.8, 1.6, 0.0], "ramp": "iron", "round": 1.8}]},
		"lower": {"on": "lower", "parts": [{"limb": [1.6, 1.4, 0.0], "ramp": "iron", "round": 1.6}]},
		"hand": {"on": "hand", "parts": [{"lift": 0.15, "ramp": "iron", "round": 4.0, "shape": [[-2, -2.4], [3, -5.2], [9, -5.6], [13.4, -2.6], [14.0, 1.4], [10, 5.0], [4, 5.2], [-2, 2.4]]}]},
		"thigh": {"on": "thigh", "parts": [{"ramp": "skin", "limb": [2.4, 2.0, 0.2], "round": 2.0}]},
		"foot": {"on": "foot", "parts": [{"ramp": "legs", "round": 1.8, "shape": [[-2.0, -2.4], [1.4, -2.4], [4.4, 0.2], [4.6, 2.0], [-2.2, 2.0]], "lift": 0.1}]},
		"shin": {"on": "shin", "parts": [{"ramp": "legs", "limb": [2.0, 2.0, 0], "round": 1.8}]},
		# hair behind the head
		"hair_b": {"on": "head", "parts": [{"ramp": "hair", "round": 3.4, "shape": [[2, -9], [-6, -9.6], [-9.4, -4], [-9.0, 2.4], [-6.0, 5.0], [0, 4]], "lift": -0.3}]},
		# face, ear, then the hair strand by strand: each a part of its own, so that a dark line lies between them
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 3.0, "shape": [[-4.6, -4.4], [7.4, -4.6], [8.0, 0.4], [7.9, 3.4], [7.0, 5.6], [5.4, 6.9], [2.0, 7.0], [-0.6, 6.2], [-3.0, 4.4], [-4.4, 2.0]], "lift": 0.5, "folds": [[[[-2, -2.0], [7.6, -2.2]], 0.9, -0.34]]},
			{"ramp": "skin", "round": 1.6, "shape": [[-4.4, 0.0], [-2.2, -0.4], [-1.9, 2.4], [-3.4, 3.4], [-4.6, 2.0]], "lift": 0.1},
			{"ramp": "hair", "round": 2.4, "shape": [[4.8, -9.8], [9.0, -7.0], [10.4, -2.0], [10.2, 3.0], [8.6, 5.4], [7.8, 1.6], [7.2, -2.0], [5.0, -5.4]], "lift": 0.08},
			{"ramp": "hair", "round": 3.4, "shape": [[-1.6, -11.0], [-7.4, -9.8], [-10.0, -5.0], [-8.6, 0.6], [-5.6, 3.4], [-3.6, 1.0], [-3.0, -5]]},
			{"ramp": "hair", "round": 2.8, "shape": [[1.0, -11.2], [6.2, -9.4], [8.4, -4.6], [7.6, -1.6], [4.6, -2.2], [2.6, -2.4], [2.2, -5]], "lift": 0.08},
			{"ramp": "hair", "round": 3.2, "shape": [[3.2, -11.0], [0.6, -11.8], [-3.8, -11.4], [-6.2, -8.0], [-4.6, -3.6], [-3.2, -0.8], [-1.0, -2.0], [0.2, -1.6], [2.8, -2.4], [3.2, -5.0], [2.6, -8.0]], "lift": 0.04},
			{"ramp": "hair", "flat": 0.95, "seam": false, "need": 0.4, "shape": [[-6.6, -6.6], [-3.8, -8.0], [-0.4, -7.4], [3.0, -8.0], [6.4, -6.4], [3.2, -6.6], [-0.2, -5.8], [-3.8, -6.6]]}]},
		# painted over the hair, or the fringe swallows them. Letters are single px: L lash, w white, D I i the eye from dark to light, h its spark, n nose, m mouth, b blush
		"eyes": {"on": "head", "parts": [
			{"stamp": ["LL..", ".LLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a4408", "I": "#e8a41c", "i": "#fff07c", "h": "#ffffff"}},
			{"stamp": [".LL", "LL.", "wD.", "wI.", ".i."], "at": [4.9, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a4408", "I": "#e8a41c", "i": "#fff07c", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}},
			{"stamp": ["bb"], "at": [-0.8, 3.9], "colours": {"b": "#f8a090"}}]},
		# half a tea egg for a dress
		"egg": {"on": "trunk", "parts": [
			{"ramp": "tin", "round": 6.3, "shape": [[-4.6, -11.6], [0.4, -12.9], [5.4, -11.6], [8.5, -7.3], [8.8, -2.9], [6.4, 2.0], [0.4, 4.5], [-5.6, 2.0], [-8.0, -2.9], [-7.7, -7.3]]},
			{"ramp": "iron", "round": 1.4, "shape": [[-8.4, -6.3], [0.4, -4.7], [9.2, -6.3], [9.2, -4.4], [0.4, -2.8], [-8.4, -4.4]]}]},
		"holes": {"on": "trunk", "parts": [{"ramp": "glow", "flat": 0.4, "seam": false, "shapes": [{"circle": [1.4, -1.2, 1.2]}, {"circle": [4.8, -1.6, 1.2]}, {"circle": [-2.4, -1.6, 1.2]}, {"circle": [3.0, 1.2, 1.1]}]}]},
		# what sits on the head and flies off when it is hit: "fly"
		"helm": {"on": "head", "parts": [
			{"ramp": "tin", "round": 3.2, "shape": [[-7.4, -8.4], [-5.0, -12.8], [0.4, -14.2], [5.8, -12.8], [8.0, -9.0], [0.4, -7.6]], "fly": [-3, -7, -120]},
			{"ramp": "iron", "round": 1.6, "shapes": [{"circle": [0.4, -16.4, 2.6]}], "holes": [{"circle": [0.4, -16.4, 1.0]}], "fly": [-3, -7, -120]}]}}}

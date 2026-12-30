extends RefCounted
## THE LOOK OF THE ONE THAT FLIES: a small bat girl, her wings are the cloth and the ribs of an old umbrella. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/flyer_body.gd out=res://art/flyer). Its wings hang on its arms and beat with them (game/flap.gd).

const BODY: Dictionary = {
	"moves": GameFlap.ALL, "poses": DrwFoeMoves.POSES,
	"line": "#140824",                  # round everything: dark, but never black
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 7.0, "shin": 6.5,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 13.0, "lower": 15.0,      # the two parts of an arm
		"neck": [0.4, -10.0], "shoulder_n": [-2.4, -8.6], "shoulder_f": [2.6, -8.6],      # how long the trunk is (the second number of neck), and how broad
		"head": 7.6, "head_size": 0.94,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"hip_n": [-1.6, 0.0], "hip_f": [1.8, -0.3],      # hips, soles, the far fist on the weapon
		"reach": 8.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"coat": ["#1c0c34", "#48226a", "#8440a0", "#c274cc", "#f6c4ee"],       # sleeves and dress
		"sash": ["#7a2c1c", "#e06a24", "#ffc23c", "#fff4a0", "#ffffff"],       # scarf
		"hair": ["#140a2c", "#30185a", "#5a3494", "#9a66cc", "#e4b8f4"],       # hair
		"skin": ["#b4685c", "#dc9678", "#f6c2a0", "#ffdfc2", "#fff0e0"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"legs": ["#140a2c", "#2a1848", "#48306c", "#74589a", "#b49cd0"],       # trousers or stockings
		"boot": ["#1c0c34", "#48226a", "#8440a0", "#c274cc", "#f6c4ee"],       # boots, cuffs, grip of the blade
		"cloth": ["#1c0c34", "#48226a", "#8440a0", "#c274cc", "#f6c4ee"],       # wings and ears
		"wood": ["#2a1a28", "#6a4038", "#ac7448", "#e4b06c", "#ffe8b0"]},       # barrel and mallet
	"order": ["wing_u_f", "wing_l_f", "hair_b", "thigh_f", "foot_f", "shin_f", "thigh_n",      # back to front
		"foot_n", "shin_n", "dress", "helm", "head", "eyes", "wing_u_n", "wing_l_n"],
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"far": 0.5,      # how much darker the far arm and leg are
	"groups": {
		"thigh": {"on": "thigh", "parts": [{"ramp": "legs", "limb": [2.8, 2.2, 0.3], "round": 2.2}]},
		"foot": {"on": "foot", "parts": [{"ramp": "boot", "round": 1.8, "shape": [[-2.0, -2.4], [1.4, -2.4], [4.6, 0.0], [4.8, 2.2], [-2.2, 2.2]], "lift": 0.1}]},
		"shin": {"on": "shin", "parts": [{"ramp": "legs", "limb": [2.2, 2.0, 0], "round": 2.0}]},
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
			{"stamp": ["LL..", ".LLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a3408", "I": "#f0981c", "i": "#ffe45c", "h": "#ffffff"}},
			{"stamp": [".LL", "LL.", "wD.", "wI.", ".i."], "at": [4.9, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a3408", "I": "#f0981c", "i": "#ffe45c", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}},
			{"stamp": ["bb"], "at": [-0.8, 3.9], "colours": {"b": "#f8a090"}}]},
		# the wings hang on the arms, so they beat with them
		"wing_u": {"on": "upper", "parts": [
			{"ramp": "cloth", "round": 3.0, "shape": [[-3, -2.0], [13.5, -2.0], [13.5, 8.0], [9.0, 12.6], [4.0, 9.0], [-1.0, 12.0], [-4.0, 7.0]]},
			{"limb": [1.2, 1.1, 0.0], "ramp": "wood", "round": 1.0}]},
		"wing_l": {"on": "lower", "parts": [
			{"ramp": "cloth", "round": 3.0, "shape": [[-1.5, -2.0], [16.6, -1.2], [12.4, 4.2], [9.4, 4.0], [5.0, 9.4], [2.0, 6.8], [-1.5, 9.0]]},
			{"limb": [1.1, 0.9, 0.0], "ramp": "wood", "round": 1.0},
			{"ramp": "wood", "round": 1.4, "shapes": [{"circle": [16.0, 0.0, 1.8]}]}]},
		# a clock case as a dress, with a pendulum
		"dress": {"on": "trunk", "parts": [
			{"ramp": "coat", "round": 3.4, "shape": [[-2.8, -9.8], [3.4, -10.0], [3.8, -6], [4.6, -1], [8.0, 5.0], [4.4, 3.6], [2.2, 6.4], [-0.6, 3.8], [-3.6, 6.0], [-6.4, 4.4], [-4.0, -1], [-3.2, -6]], "folds": [[[[-1.4, -3], [-2.6, 4]], 0.5, -0.45]]},
			{"ramp": "sash", "round": 1.2, "shape": [[-1.2, -10.6], [1.2, -9.0], [3.8, -10.6], [3.4, -7.4], [1.2, -8.2], [-1.0, -7.2]]}]},
		# what sits on the head and flies off when it is hit: "fly"
		"helm": {"on": "head", "parts": [
			{"ramp": "cloth", "round": 2.2, "shape": [[-8.6, -7.4], [-11.4, -17.4], [-2.8, -11.0]], "lift": 0.05},
			{"ramp": "cloth", "round": 2.2, "shape": [[2.0, -11.2], [8.4, -17.0], [8.4, -7.6]], "lift": 0.12}]}}}

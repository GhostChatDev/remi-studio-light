extends RefCounted
## THE LOOK OF THE WALKER: the maid of the clock, a dial in her hair, a pendulum at her dress, and the key that winds it as a club. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/foe_body.gd out=res://art/foe). Moves: the foe library, kit/draw/drw_foe_moves.gd.

const BODY: Dictionary = {
	"moves": DrwFoeMoves.ALL, "poses": DrwFoeMoves.POSES,
	"line": "#1c0a20",                  # round everything: dark, but never black
	"touch": "#fffaf0",                 # a few white touches beside that line, where the light falls
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 15.5, "shin": 15.0,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 11.5, "lower": 11.5,      # the two parts of an arm
		"neck": [0.4, -16.5], "shoulder_n": [-1.8, -13.6], "shoulder_f": [2.8, -13.8],      # how long the trunk is (the second number of neck), and how broad
		"head": 9.2, "head_size": 1.1,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"grip": 8.0,      # hips, soles, the far fist on the weapon
		"reach": 36.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"coat": ["#2a0f2a", "#5e2140", "#9a3c46", "#d07052", "#f6b880"],       # sleeves and dress
		"sash": ["#4a0c30", "#a01c3c", "#f04a3c", "#ff9a5a", "#fff0c0"],       # scarf
		"hair": ["#1e0c20", "#44203a", "#74384c", "#b06a64", "#f0b89c"],       # hair
		"skin": ["#b4685c", "#dc9678", "#f6c2a0", "#ffdfc2", "#fff0e0"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"shirt": ["#5a4a6a", "#a89a9c", "#e6d8b8", "#fbf2d2", "#ffffff"],       # what is pale: apron, cap, cuffs
		"legs": ["#170c24", "#2e1a3c", "#4c2f54", "#74506e", "#a88294"],       # trousers or stockings
		"boot": ["#170c24", "#2e1a3c", "#5e2140", "#9a3c46", "#d07052"],       # boots, cuffs, grip of the blade
		"gold": ["#7a3a1c", "#c07a2c", "#f0b848", "#ffe28a", "#fff6cc"],       # buckle
		"brass": ["#4a2420", "#9a5a24", "#dc9a34", "#ffd468", "#fff6c0"],       # key, buttons, pendulum
		"dial": ["#5a4a6a", "#a89a9c", "#e6d8b8", "#fbf2d2", "#ffffff"]},       # the dial in her hair
	"order": ["hair_b", "upper_f", "lower_f", "hand_f", "thigh_f", "foot_f", "shin_f", "thigh_n", "foot_n", "shin_n",      # back to front
		"trunk", "dress", "collar", "head", "eyes", "helm", "weapon", "upper_n", "lower_n", "hand_n"],
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"groups": {
		"upper": {"on": "upper", "parts": [{"ramp": "coat", "limb": [4.0, 2.6, 0.6], "round": 2.8}]},
		"lower": {"on": "lower", "parts": [
			{"ramp": "shirt", "limb": [2.4, 2.8, 0], "round": 2.4},
			{"ramp": "brass", "round": 1.4, "shape": [[8.4, -3.3], [10.4, -3.2], [10.4, 3.2], [8.4, 3.3]]}]},
		"hand": {"on": "hand", "parts": [{"ramp": "skin", "round": 2.0, "shape": [[-2.2, -1.8], [2.0, -1.8], [2.6, -0.4], [2.2, 1.4], [-2.0, 1.8]], "lift": 0.25}]},
		"thigh": {"on": "thigh", "parts": [{"ramp": "legs", "limb": [3.9, 3.1, 0.5], "round": 3.2}]},
		"foot": {"on": "foot", "parts": [{"ramp": "boot", "round": 2.6, "shape": [[-3.2, -3.0], [1.6, -3.2], [4.6, -1.4], [7.4, 0.0], [8.0, 2.9], [-3.0, 2.9], [-3.6, 0.4]], "lift": 0.08}]},
		"shin": {"on": "shin", "parts": [
			{"ramp": "legs", "round": 2.8, "shape": [[-2.0, -3.0], [3.0, -3.4], [9.0, -2.9], [9.0, 2.4], [2.6, 2.9], [-2.0, 3.0]]},
			{"ramp": "boot", "round": 2.6, "shape": [[7.4, -3.1], [1, 1, -2.6], [1, 1, 2.6], [7.4, 2.8]]}]},
		"trunk": {"on": "trunk", "parts": [
			{"ramp": "skin", "round": 2.4, "shape": [[-2.0, -22.5], [3.6, -22.5], [3.8, -14], [-2.0, -14]], "lift": -0.12},
			{"ramp": "shirt", "round": 4.4, "shape": [[-3.6, -15.0], [3.4, -15.4], [5.0, -11.0], [3.6, -5.4], [4.4, 0], [4.6, 3.4], [0.6, 4.2], [-3.8, 3.0], [-3.4, -5]]},
			{"ramp": "gold", "round": 1.4, "shape": [[-3.6, -4.2], [4.0, -4.6], [4.4, -2.4], [-3.6, -2.0]]}]},
		"collar": {"on": "trunk", "parts": [
			{"ramp": "shirt", "round": 1.8, "shape": [[-4.4, -16.6], [0.6, -14.6], [5.2, -16.8], [5.6, -14.4], [0.8, -12.2], [-4.8, -14.0]], "lift": 0.1},
			{"ramp": "sash", "round": 1.2, "shape": [[-0.8, -14.6], [1.0, -13.6], [3.2, -14.8], [3.0, -11.6], [1.0, -12.4], [-1.0, -11.6]]}]},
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
			{"stamp": ["LL..", ".LLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#6a0c24", "I": "#d8303c", "i": "#ff9a5a", "h": "#ffffff"}},
			{"stamp": [".LL", "LL.", "wD.", "wI.", ".i."], "at": [4.9, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#6a0c24", "I": "#d8303c", "i": "#ff9a5a", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}},
			{"stamp": ["bb"], "at": [-0.8, 3.9], "colours": {"b": "#f8a090"}}]},
		# give the box of its blow in the data the same reach
		"weapon": {"on": "weapon", "parts": [
			{"ramp": "brass", "round": 2.2, "shape": [[-9, -2.0], [35, -2.0], [35, 2.0], [-9, 2.0]]},
			{"holes": [{"circle": [-13.0, 0.0, 2.6]}], "lift": 0.1, "ramp": "brass", "round": 3.4, "shapes": [{"circle": [-13.0, 0.0, 6.4]}]},
			{"lift": 0.1, "ramp": "brass", "round": 3.0, "shape": [[21, 1], [36.6, 1], [36.6, 13.6], [31.6, 13.6], [31.6, 8.0], [26.6, 8.0], [26.6, 13.6], [21, 13.6]]},
			{"ramp": "brass", "round": 2.0, "shape": [[17.6, -4.0], [20.4, -4.0], [20.4, 4.0], [17.6, 4.0]]}]},
		# a clock case as a dress, with a pendulum
		"dress": {"on": "trunk", "parts": [
			{"ramp": "coat", "round": 5.6, "shape": [[-4.2, -15.4], [4.2, -15.6], [5.2, -11], [4.0, -5], [6.6, 0], [10.4, 8], [13.0, 16.0, -0.3, 0], [6.0, 17.6, -0.4, 0], [-2.0, 17.6, -0.5, 0], [-11.4, 15.6, -0.6, 0], [-8.4, 7], [-5.4, 0], [-3.8, -5], [-5.0, -10]], "folds": [[[[-3.0, 0], [-6.4, 16]], 0.7, -0.5], [[[7.0, 1], [9.4, 16]], 0.6, -0.4]]},
			{"ramp": "shirt", "round": 2.4, "shape": [[-1.0, -14.6], [4.0, -14.8], [4.4, -6], [3.4, -3.4], [0.0, -3.2], [-0.8, -8]]},
			{"ramp": "shirt", "round": 3.0, "shape": [[-0.6, -3.6], [4.8, -3.8], [7.4, 4], [9.0, 12.6, -0.3, 0], [3.6, 13.8, -0.4, 0], [-1.6, 13.0, -0.5, 0], [-1.4, 4]], "lift": 0.04, "folds": [[[[3.0, -1], [4.0, 12]], 0.5, -0.35]]},
			{"ramp": "brass", "round": 1.4, "shape": [[-4.4, -5.4], [4.4, -5.8], [4.8, -3.0], [-4.6, -2.6]]},
			{"ramp": "brass", "round": 1.0, "shape": [[3.4, -3.0], [4.8, -3.0], [5.4, 4.6], [4.0, 4.6]], "fly": [6, 10, 80]},
			{"ramp": "brass", "round": 2.6, "lift": 0.2, "shapes": [{"circle": [4.8, 6.0, 3.0]}], "fly": [6, 10, 80]}]},
		# what sits on the head and flies off when it is hit: "fly"
		"helm": {"on": "head", "parts": [
			{"ramp": "shirt", "round": 1.8, "shape": [[-7.8, -8.6], [-6.4, -13.4], [-3.4, -12.6], [-0.8, -14.8], [2.0, -13.4], [5.0, -14.2], [7.2, -9.6], [4.4, -10.6], [0.2, -11.4], [-4.4, -10.2]], "lift": 0.08},
			{"ramp": "brass", "round": 2.4, "shapes": [{"circle": [-6.8, -9.6, 5.4]}], "fly": [-14, -20, -160]},
			{"ramp": "dial", "round": 1.6, "lift": 0.2, "shapes": [{"circle": [-6.8, -9.6, 3.9]}], "fly": [-14, -20, -160]},
			{"stamp": ["d..", "d..", "dd."], "at": [-7.0, -11.8], "colours": {"d": "#4a1430"}}]}}}

extends RefCounted
## THE LOOK OF THE RIVAL: a keeper of the gate, black hair under a wide straw hat, a crimson coat, a heavy blade. Made to be changed, like hero_body.gd (its top
## says how to see and to bake; here body=res://game/foe_body.gd out=res://art/foe). As a black shape he must be another one than the hero: hat, long hair, blade.

const BODY: Dictionary = {
	"own_moves": GameSteps.ALL, "own_poses": GameSteps.POSES,      # guard, low cut, throw, falling and getting up: steps.gd
	"line": "#180c1c",                  # round everything: dark, but never black
	"touch": "#fffaf0",                 # a few white touches beside that line, where the light falls
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 19.0, "shin": 18.5,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 11.0, "lower": 11.0,      # the two parts of an arm
		"neck": [0.4, -16.5], "shoulder_n": [-1.8, -13.6], "shoulder_f": [2.8, -13.8],      # how long the trunk is (the second number of neck), and how broad
		"head": 9.2, "head_size": 1.1,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"reach": 48.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"coat": ["#2e0a20", "#6c1830", "#a82c3a", "#d8584c", "#f6a07c"],       # the coat: the colour one remembers from afar
		"lining": ["#14142a", "#26304a", "#3c5464", "#648890", "#a4c8c0"],       # inside of the coat
		"trim": ["#14242c", "#28505a", "#488688", "#86c0b0", "#d0f0d8"],       # cuffs
		"sash": ["#14242c", "#28505a", "#488688", "#86c0b0", "#d0f0d8"],       # scarf and collar: much lighter or darker than the coat
		"hair": ["#0e0a1c", "#221c42", "#40366a", "#6e6098", "#b8acd8"],       # hair
		"skin": ["#a45a4c", "#cc8464", "#eeb088", "#ffd2a6", "#ffe8cc"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"shirt": ["#1c0e1e", "#3a2234", "#5c3c48", "#8c6464", "#c8a08c"],       # under the coat
		"legs": ["#160e20", "#2e2238", "#4c3c50", "#78626c", "#b09c94"],       # trousers
		"boot": ["#120e1a", "#2a2230", "#4a3a44", "#7a5e5c", "#b49078"],       # boots, grip
		"straw": ["#4a2a24", "#8f5c34", "#cc9848", "#f0cc74", "#fff0b4"],       # the hat
		"gold": ["#7a3a1c", "#c07a2c", "#f0b848", "#ffe28a", "#fff6cc"],       # buckle and hilt
		"steel": ["#281a34", "#5a4458", "#a08088", "#e0c8b8", "#ffffff"]},       # the blade; its light: RIVAL_LIGHT in bout.gd
	"order": ["sash_end", "sash", "mane", "under", "hair_b", "upper_f", "lower_f", "hand_f", "thigh_f", "foot_f", "shin_f", "trunk",      # back to front
		"thigh_n", "foot_n", "shin_n", "tails", "coat", "collar", "head", "eyes", "hat", "weapon", "upper_n", "lower_n", "hand_n"],
	# What flies behind by itself: where it hangs, how long, in how many pieces.
	"cloth": {
		"sash": {"on": "trunk", "at": [-3.4, -15.2], "long": 28.0, "pieces": 4, "weight": 1.2, "out": [-1.0, 0.35], "stiff": 0.08},
		"sash_end": {"on": "trunk", "at": [-2.8, -15.8], "long": 19.0, "pieces": 3, "weight": 1.0, "out": [-1.0, 0.0], "stiff": 0.1},
		"tails": {"on": "trunk", "at": [-3.0, -1.6], "long": 28.0, "pieces": 2, "weight": 8.0, "out": [0.4, 1.0], "stiff": 0.5},
		"under": {"on": "trunk", "at": [1.8, -1.0], "long": 25.0, "pieces": 2, "weight": 8.0, "out": [0.8, 1.0], "stiff": 0.5},
		"mane": {"on": "head", "at": [-7.4, 1.0], "long": 32.0, "pieces": 4, "weight": 1.2, "out": [-0.8, 0.8], "stiff": 0.14}},
	"groups": {
		# the scarf
		"sash": {"on": "sash", "parts": [{"ramp": "sash", "ribbon": [1.8, 2.4, 2.8, 2.8, 1.4], "round": 2.4, "lift": 0.04, "folds": [[0.6, -0.3]]}]},
		"sash_end": {"on": "sash_end", "parts": [{"ramp": "sash", "ribbon": [1.6, 2.0, 2.2, 1.2], "round": 2.2, "lift": -0.35}]},
		# long hair that flies
		"mane": {"on": "mane", "parts": [{"ramp": "hair", "ribbon": [1.8, 3.6, 3.8, 2.8, 0.6], "round": 3.0, "lift": 0.08, "folds": [[0.3, -0.4]]}]},
		# the skirt of the coat, or the cape
		"tails": {"on": "tails", "parts": [{"ramp": "coat", "ribbon": [3.2, 5.4, 6.8], "round": 5.0, "folds": [[0.3, -0.45], [-0.45, -0.3]]}]},
		# the far side of the coat
		"under": {"on": "under", "parts": [{"ramp": "lining", "ribbon": [2.8, 4.4, 5.2], "round": 4.4, "folds": [[0.3, -0.3]]}]},
		"upper": {"on": "upper", "parts": [{"ramp": "coat", "limb": [3.1, 2.7, 0.3], "round": 2.6}]},
		"lower": {"on": "lower", "parts": [
			{"ramp": "coat", "limb": [2.7, 3.5, 0.0], "round": 2.6},
			{"ramp": "trim", "round": 1.8, "shape": [[7.2, -3.6], [9.6, -3.5], [9.6, 3.5], [7.2, 3.6]]}]},
		"hand": {"on": "hand", "parts": [{"ramp": "skin", "round": 2.0, "shape": [[-2.2, -1.8], [2.0, -1.8], [2.6, -0.4], [2.2, 1.4], [-2.0, 1.8]], "lift": 0.25}]},
		"thigh": {"on": "thigh", "parts": [{"ramp": "legs", "limb": [3.9, 3.1, 0.5], "round": 3.2}]},
		"foot": {"on": "foot", "parts": [{"ramp": "boot", "round": 2.6, "shape": [[-3.2, -3.0], [1.6, -3.2], [4.6, -1.4], [7.4, 0.0], [8.0, 2.9], [-3.0, 2.9], [-3.6, 0.4]], "lift": 0.08}]},
		"shin": {"on": "shin", "parts": [
			{"ramp": "legs", "round": 2.8, "shape": [[-2.0, -3.0], [3.0, -3.4], [9.0, -2.9], [9.0, 2.4], [2.6, 2.9], [-2.0, 3.0]]},
			{"ramp": "boot", "round": 2.6, "shape": [[7.4, -3.1], [1, 1, -2.6], [1, 1, 2.6], [7.4, 2.8]]},
			{"ramp": "trim", "round": 1.8, "shape": [[6.0, -4.0], [8.8, -4.1], [8.8, 3.8], [6.0, 3.7]], "lift": 0.1}]},
		"trunk": {"on": "trunk", "parts": [
			{"ramp": "skin", "round": 2.4, "shape": [[-2.0, -22.5], [3.6, -22.5], [3.8, -14], [-2.0, -14]], "lift": -0.12},
			{"ramp": "shirt", "round": 4.4, "shape": [[-3.6, -15.0], [3.4, -15.4], [5.0, -11.0], [3.6, -5.4], [4.4, 0], [4.6, 3.4], [0.6, 4.2], [-3.8, 3.0], [-3.4, -5]]},
			{"ramp": "gold", "round": 1.4, "shape": [[-3.6, -4.2], [4.0, -4.6], [4.4, -2.4], [-3.6, -2.0]]}]},
		# open in front: one part behind, one narrow part before
		"coat": {"on": "trunk", "parts": [
			{"ramp": "coat", "round": 4.6, "shape": [[-4.8, -14.2], [-1.0, -16.2], [1.8, -15.6], [2.4, -10.6], [0.6, -5.4], [1.6, 1.4], [-1.2, 2.6], [-5.4, 1.6], [-3.8, -5.4], [-5.0, -9.6]], "folds": [[[[-1.0, -11], [-1.8, -3]], 0.6, -0.4]]},
			{"ramp": "coat", "round": 2.0, "shape": [[4.0, -15.0], [5.9, -12.2], [4.8, -5.4], [6.2, 1.6], [4.4, 1.8], [3.2, -5.2], [4.2, -10.6]], "lift": 0.15}]},
		"collar": {"on": "trunk", "parts": [{"ramp": "sash", "round": 2.8, "shape": [[-5.0, -18.0], [-2.4, -19.2], [1.0, -17.4], [4.8, -18.4], [6.2, -16.0], [4.6, -13.4], [0.6, -12.4], [-4.0, -13.2], [-5.8, -15.4]], "lift": 0.06, "folds": [[[[-3.8, -15.8], [1.0, -14.4], [5.2, -15.6]], 0.5, -0.4]]}]},
		# hair behind the head
		"hair_b": {"on": "head", "parts": [{"ramp": "hair", "round": 3.4, "shape": [[2, -8], [-6, -8], [-9.4, -3], [-9.4, 3], [-6.0, 7.0], [-2, 6]], "lift": -0.3}]},
		# face, ear, then the hair strand by strand: each a part of its own, so that a dark line lies between them
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 3.0, "shape": [[-4.6, -4.4], [7.4, -4.6], [8.0, 0.4], [7.9, 3.4], [7.0, 5.6], [5.4, 6.9], [2.0, 7.0], [-0.6, 6.2], [-3.0, 4.4], [-4.4, 2.0]], "lift": 0.5, "folds": [[[[-2, -2.0], [7.6, -2.2]], 0.9, -0.34]]},
			{"ramp": "skin", "round": 1.6, "shape": [[-4.4, 0.0], [-2.2, -0.4], [-1.9, 2.4], [-3.4, 3.4], [-4.6, 2.0]], "lift": 0.1},
			{"ramp": "hair", "round": 3.0, "shape": [[-2.0, -8.0], [-8.6, -6.6], [-9.4, -0.6], [-7.4, 4.0], [-5.0, 2.0], [-3.4, -2.0]]},
			{"ramp": "hair", "round": 2.0, "shape": [[-3.4, -6.0], [-5.2, -1.0], [-5.2, 4.6], [-4.0, 9.6], [-2.6, 4.6], [-2.0, 0.0], [-1.0, -5.0]], "lift": 0.06},
			{"ramp": "hair", "round": 2.2, "shape": [[5.0, -7.0], [8.8, -6.0], [9.8, -1.6], [9.0, 4.4], [7.8, 0.8], [7.0, -2.0]], "lift": 0.08},
			{"ramp": "hair", "round": 2.6, "shape": [[-3.0, -7.0], [7.4, -7.0], [7.0, -2.4], [5.6, -0.4], [4.4, -2.6], [2.4, -0.2], [1.0, -2.6], [-1.4, 0.2], [-3.0, -3.0]], "lift": 0.1}]},
		# painted over the hair, or the fringe swallows them. Letters are single px: L lash, w white, D I i the eye from dark to light, h its spark, n nose, m mouth, b blush
		"eyes": {"on": "head", "parts": [
			{"stamp": ["LLLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, 0.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#4a0c1c", "I": "#c42838", "i": "#ff8468", "h": "#ffffff"}},
			{"stamp": ["LLL", "wD.", "wI.", ".i."], "at": [4.9, 0.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#4a0c1c", "I": "#c42838", "i": "#ff8468", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}}]},
		"hat": {"on": "head", "parts": [{"ramp": "straw", "round": 3.4, "shape": [[-15.4, -2.8], [-6.0, -10.6], [0.4, -16.0], [7.0, -10.8], [15.8, -4.0], [14.4, -2.6], [4.0, -5.2], [-5.0, -4.6], [-14.2, -1.6]], "lift": 0.05, "folds": [[[[-1.0, -14.5], [-9.0, -5.4]], 0.5, -0.35], [[[0.6, -14.5], [0.0, -4.6]], 0.5, -0.35], [[[2.0, -14.5], [9.0, -5.0]], 0.5, -0.35]]}]},
		"weapon": {"on": "weapon", "parts": [
			{"ramp": "boot", "round": 1.8, "shape": [[-6.5, -1.4], [3, -1.4], [3, 1.4], [-6.5, 1.4]]},
			{"ramp": "gold", "round": 1.8, "shapes": [{"circle": [-7.6, 0, 1.9]}]},
			{"ramp": "steel", "round": 2.8, "shape": [[3, -2.4], [18, -3.6], [34, -6.4], [44, -6.0], [48, 1.0], [40, 4.0], [20, 3.4], [3, 2.4]], "lift": 0.2},
			{"ramp": "steel", "round": 2.4, "shape": [[3, 1.0], [20, 1.6], [40, 1.8], [48, 1.0], [40, 4.2], [20, 3.6], [3, 2.5]], "seam": false, "flat": 0.0},
			{"ramp": "gold", "round": 1.8, "shape": [[1.6, -3.8], [3.6, -3.8], [3.6, 3.8], [1.6, 3.8]]}]}}}

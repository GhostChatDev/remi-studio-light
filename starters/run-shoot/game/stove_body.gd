extends RefCounted
## THE LOOK OF THE STOVE THAT CHARGES: low, of iron, a fire behind its teeth, and a driver with goggles in it. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/stove_body.gd out=res://art/stove). Its moves: foe_moves.gd.

const BODY: Dictionary = {
	"moves": GameFoeMoves.STOVE, "poses": DrwFoeMoves.POSES,
	"line": "#0c0a1a",                  # round everything: dark, but never black
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 8.0, "shin": 7.5,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 8.0, "lower": 8.0,      # the two parts of an arm
		"neck": [-3.0, -25.0], "shoulder_n": [-8.0, -22.0], "shoulder_f": [3.0, -22.0],      # how long the trunk is (the second number of neck), and how broad
		"head": 8.0, "head_size": 1.0,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"ankle": 3.5, "hip_n": [-11.0, 0.0], "hip_f": [11.0, -0.4],      # hips, soles, the far fist on the weapon
		"reach": 10.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"coat": ["#100c20", "#3a2440", "#6c3a50", "#a8605c", "#ecb088"],       # sleeves and dress
		"sash": ["#7a2c1c", "#c8481c", "#f08a2c", "#ffd05c", "#fff4a0"],       # scarf
		"hair": ["#0e0a18", "#241c34", "#443454", "#74586e", "#c09a94"],       # hair
		"skin": ["#a45a4c", "#cc8464", "#eeb088", "#ffd2a6", "#ffe8cc"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"glow": ["#7a2c1c", "#e06a24", "#ffc23c", "#fff4a0", "#ffffff"],       # what burns inside
		"iron": ["#0c1024", "#28324c", "#4c627c", "#86a4b0", "#dcf0e8"],       # iron: bucket, hoops, handle, pipes
		"plate": ["#100c20", "#3a2440", "#6c3a50", "#a8605c", "#ecb088"]},       # the plates of iron
	"order": ["thigh_f", "foot_f", "shin_f", "chimney", "hair_b", "bust", "collar", "head",      # back to front
		"eyes", "helm", "box", "top", "teeth", "thigh_n", "foot_n", "shin_n"],
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"groups": {
		"thigh": {"on": "thigh", "parts": [{"limb": [5.2, 4.8, 0.0], "ramp": "iron", "round": 3.0}]},
		"foot": {"on": "foot", "parts": [{"ramp": "iron", "round": 2.8, "shape": [[-5.0, -2.4], [3.6, -3.2], [8.0, -0.6], [8.6, 3.2], [-5.2, 3.2]]}]},
		"shin": {"on": "shin", "parts": [{"limb": [4.8, 5.0, 0.0], "ramp": "iron", "round": 3.4}]},
		"collar": {"on": "trunk", "parts": [{"ramp": "sash", "round": 2.4, "shape": [[-8.8, -28.2], [-3.0, -26.0], [3.0, -28.6], [4.2, -25.4], [-2.6, -22.6], [-10.0, -25.0]], "lift": 0.05}]},
		# hair behind the head
		"hair_b": {"on": "head", "parts": [{"ramp": "hair", "round": 3.4, "shape": [[2, -9], [-6, -9.6], [-9.4, -5], [-12.6, 0.6], [-9.2, 0.6], [-11.6, 5.0], [-7.6, 4.4], [-8.0, 8.6], [-4.6, 6.6], [-1.4, 7.4], [1, 3]], "lift": -0.34}]},
		# face, ear, then the hair strand by strand: each a part of its own, so that a dark line lies between them
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 3.0, "shape": [[-4.6, -4.4], [7.4, -4.6], [8.0, 0.4], [7.9, 3.4], [7.0, 5.6], [5.4, 6.9], [2.0, 7.0], [-0.6, 6.2], [-3.0, 4.4], [-4.4, 2.0]], "lift": 0.5, "folds": [[[[-2, -2.0], [7.6, -2.2]], 0.9, -0.34]]},
			{"ramp": "skin", "round": 1.6, "shape": [[-4.4, 0.0], [-2.2, -0.4], [-1.9, 2.4], [-3.4, 3.4], [-4.6, 2.0]], "lift": 0.1},
			{"ramp": "hair", "round": 3.0, "shape": [[-1.8, -9.8], [-8.4, -8.6], [-13.0, -7.4], [-10.0, -5.2], [-13.4, -1.6], [-9.6, -1.8], [-10.4, 2.6], [-6.8, 0.6], [-4.6, -3]]},
			{"ramp": "hair", "round": 2.2, "shape": [[-3.6, -6.0], [-6.2, -1.0], [-6.0, 3.2], [-4.4, 7.6], [-2.8, 3.6], [-2.2, 0.0], [-1.0, -5.0]], "lift": 0.02},
			{"ramp": "hair", "round": 2.4, "shape": [[5.0, -9.6], [8.8, -7.4], [10.4, -3.0], [9.2, 1.6], [7.8, -0.6], [7.0, -2.6], [4.6, -5.2]], "lift": 0.1},
			{"ramp": "hair", "round": 2.6, "shape": [[2.0, -10.6], [6.8, -8.2], [7.6, -3.6], [6.2, -0.4], [5.0, -3.0], [3.8, -0.8], [2.2, -3.4], [0.6, -8.0]], "lift": 0.1},
			{"ramp": "hair", "round": 3.6, "shape": [[4.6, -10.4], [6.6, -13.2], [1.6, -12.0], [-0.4, -15.2], [-2.4, -12.0], [-7.2, -13.4], [-6.2, -10.0], [-6.6, -6.0], [-3.6, -3.0], [-2.4, 0.8], [-0.6, -3.2], [1.0, 0.0], [2.4, -4.2], [4.2, -7.0]], "lift": 0.04},
			{"ramp": "hair", "flat": 0.95, "seam": false, "need": 0.4, "shape": [[-6.4, -7.4], [-3.8, -8.6], [-0.6, -8.0], [2.6, -8.4], [4.6, -7.2], [2.6, -7.0], [-0.4, -6.4], [-3.6, -7.2]]}]},
		# painted over the hair, or the fringe swallows them. Letters are single px: L lash, w white, D I i the eye from dark to light, h its spark, n nose, m mouth, b blush
		"eyes": {"on": "head", "parts": [
			{"stamp": ["LL..", ".LLL", ".wDD", ".wIh", ".iiI"], "at": [-0.6, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a1c08", "I": "#e8501c", "i": "#ffb43c", "h": "#ffffff"}},
			{"stamp": [".LL", "LL.", "wD.", "wI.", ".i."], "at": [4.9, -1.0], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#7a1c08", "I": "#e8501c", "i": "#ffb43c", "h": "#ffffff"}},
			{"stamp": ["n"], "at": [4.4, 4.0], "colours": {"n": "#e0906e"}},
			{"stamp": ["mm"], "at": [3.2, 5.9], "colours": {"m": "#a8453f"}}]},
		# the stove that is driven
		"box": {"on": "trunk", "parts": [
			{"ramp": "plate", "round": 7.6, "shape": [[-23, -21.4], [20, -23.0], [27, -16.6], [28, -5.4], [23, 3.4], [-20, 3.9], [-26, -3.8], [-26, -15.0]]},
			{"lift": 0.2, "ramp": "iron", "round": 1.9, "shapes": [{"circle": [-20, -16.6, 1.6]}, {"circle": [-20, -1.4, 1.6]}, {"circle": [-6, -17.4, 1.6]}, {"circle": [-6, -0.6, 1.6]}]}]},
		"top": {"on": "trunk", "parts": [
			{"ramp": "iron", "round": 2.8, "shape": [[-26, -24.6], [24, -26.2], [30, -21.9], [-26, -20.1]]},
			{"ramp": "iron", "round": 2.5, "shape": [[23, -23.8], [30, -30.2], [36, -32.6], [33.4, -27.0], [30, -21.4]]}]},
		"teeth": {"on": "trunk", "parts": [
			{"flat": 0.25, "ramp": "glow", "seam": false, "shape": [[2, -16.0], [26, -17.0], [27, -5.0], [3, -4.0]]},
			{"ramp": "iron", "round": 1.6, "shapes": [[[6, -17.0], [9, -17.0], [9.4, -3.0], [6.4, -3.0]], [[12.6, -17.6], [15.6, -17.6], [16, -3.0], [13, -3.0]], [[19.4, -18.0], [22.4, -18.0], [23, -3.6], [20, -3.4]]]}]},
		"bust": {"on": "trunk", "parts": [{"ramp": "coat", "round": 3.6, "shape": [[-9.6, -30], [2.4, -30.4], [4.4, -22], [-11.4, -22]]}]},
		"chimney": {"on": "trunk", "parts": [
			{"ramp": "iron", "round": 3.0, "shape": [[-23, -24], [-23, -42], [-16, -42], [-16, -24]], "fly": [-14, -24, -150]},
			{"ramp": "plate", "round": 2.6, "shape": [[-25.4, -40], [-23.6, -45], [-15.4, -45], [-13.6, -40]], "fly": [-14, -24, -150]}]},
		# what sits on the head and flies off when it is hit: "fly"
		"helm": {"on": "head", "parts": [
			{"ramp": "iron", "round": 1.4, "shape": [[-9.8, -7.2], [0, -5.6], [9.8, -7.8], [10.0, -4.8], [0, -2.8], [-10.0, -4.2]]},
			{"ramp": "glow", "round": 2.0, "shapes": [{"circle": [1.6, -5.6, 3.2]}, {"circle": [7.4, -6.2, 2.6]}]}]}}}

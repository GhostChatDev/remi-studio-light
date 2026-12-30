extends RefCounted
## THE LOOK OF THE BIG ONE AT THE END: a stoker as high as two heroes, hair like a flame, a boiler as armour with the fire in it, iron fists. Made to be changed, like hero_body.gd (its top says how
## to see and to bake; here body=res://game/boiler_body.gd out=res://art/boiler). Its moves: foe_moves.gd.

const BODY: Dictionary = {
	"moves": GameFoeMoves.BIG, "poses": DrwFoeMoves.POSES,
	"line": "#0e0a18",                  # round everything: dark, but never black
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},      # the same face in every picture, px for px; only a real fall turns the head
	"bones": {
		"thigh": 15.0, "shin": 14.0,       # longer legs: bigger steps, a slimmer hero. Every move fits by itself
		"upper": 27.0, "lower": 27.0,      # the two parts of an arm
		"neck": [2.0, -73.0], "shoulder_n": [-20.0, -58.0], "shoulder_f": [27.0, -58.0],      # how long the trunk is (the second number of neck), and how broad
		"head": 18.0, "head_size": 2.0,        # 1.3 is a child or a toy, 0.9 a tall grown-up
		"ankle": 7.0, "ball": 9.0, "heel": -11.0, "hip_f": [17.0, -0.6], "hip_n": [-17.0, 0.0], "toe": 16.0,      # hips, soles, the far fist on the weapon
		"reach": 20.0},                    # of the blade, from the fist: give the boxes in game/data.gd the same
	# Five colours each, dark to light: line, shadow, body, light, edge. Shadows go towards blue or violet, never only darker.
	"ramps": {
		"hair": ["#6a1c18", "#c0401c", "#f58a24", "#ffcc4c", "#fff8c0"],       # hair
		"skin": ["#a45a4c", "#cc8464", "#eeb088", "#ffd2a6", "#ffe8cc"],       # face and hands; its darkest tone is soft, or the cheek looks cut
		"copper": ["#2c0f22", "#6e2634", "#b4503a", "#e88a4c", "#ffd08a"],       # kettle, lid, bands
		"glow": ["#7a2c1c", "#e06a24", "#ffc23c", "#fff4a0", "#ffffff"],       # what burns inside
		"iron": ["#0c1024", "#28324c", "#4c627c", "#86a4b0", "#dcf0e8"],       # iron: bucket, hoops, handle, pipes
		"plate": ["#0e0c22", "#2e2848", "#5a4a68", "#947c88", "#dcc8b4"]},       # the plates of iron
	"order": ["upper_f", "lower_f", "hand_f", "thigh_f", "foot_f", "shin_f", "pipes", "hair_b", "belly", "bands",      # back to front
		"door", "collar", "head", "eyes", "thigh_n", "foot_n", "shin_n", "upper_n", "lower_n", "hand_n"],
	"apart": 0,      # beaten, a person stays whole; only the hat flies
	"far": 0.55,      # how much darker the far arm and leg are
	"groups": {
		"upper": {"on": "upper", "parts": [{"limb": [8.0, 7.6, 0.0], "ramp": "copper", "round": 7.0}]},
		"lower": {"on": "lower", "parts": [
			{"limb": [7.6, 9.0, 0.0], "ramp": "copper", "round": 7.4},
			{"ramp": "iron", "round": 4.0, "shape": [[15, -10.6], [21, -11], [21, 11], [15, 10.6]]}]},
		"hand": {"on": "hand", "parts": [{"folds": [[[[2, -8], [14, -7]], 0.6, -0.4], [[[2, 1], [15, 1]], 0.6, -0.4]], "ramp": "iron", "round": 8.0, "shape": [[-5, -10], [6, -13], [15, -9], [18, 0], [15, 9], [5, 12.6], [-5, 10]]}]},
		"thigh": {"on": "thigh", "parts": [{"limb": [9.0, 8.4, 0.0], "ramp": "iron", "round": 7.0}]},
		"foot": {"on": "foot", "parts": [{"ramp": "copper", "round": 5.6, "shape": [[-12, -5], [7, -7], [17, -2], [18.6, 7], [-12.6, 7]]}]},
		"shin": {"on": "shin", "parts": [{"limb": [8.4, 9.6, 0.0], "ramp": "iron", "round": 7.4}]},
		"collar": {"on": "trunk", "parts": [
			{"ramp": "skin", "round": 4.0, "shape": [[-5, -78], [9, -78], [9, -70], [-5, -70]], "lift": -0.2},
			{"ramp": "iron", "round": 5.0, "shape": [[-20, -72], [-10, -78], [4, -74], [16, -78], [26, -71], [22, -64], [3, -60], [-17, -64]]}]},
		# hair behind the head
		"hair_b": {"on": "head", "parts": [{"ramp": "hair", "round": 6.0, "shape": [[3, -9.6], [-5, -11], [-10, -7], [-14, -9], [-12.4, -3], [-17, -1], [-12.6, 3], [-15, 9], [-9.6, 7.4], [-9, 13], [-5, 9], [0, 5]], "lift": -0.22}]},
		# face, ear, then the hair strand by strand: each a part of its own, so that a dark line lies between them
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 5.1, "shape": [[-4.6, -4.4], [7.4, -4.6], [8.0, 0.4], [7.9, 3.4], [7.0, 5.6], [5.4, 6.9], [2.0, 7.0], [-0.6, 6.2], [-3.0, 4.4], [-4.4, 2.0]], "lift": 0.5, "folds": [[[[-2, -2.0], [7.6, -2.2]], 0.9, -0.34]]},
			{"ramp": "skin", "round": 2.72, "shape": [[-4.4, 0.0], [-2.2, -0.4], [-1.9, 2.4], [-3.4, 3.4], [-4.6, 2.0]], "lift": 0.1},
			{"ramp": "hair", "round": 4.6, "shape": [[4.6, -9.8], [9.0, -8.0], [13.0, -10.4], [11.0, -4.4], [12.4, 0.4], [9.6, -0.6], [8.8, 3.4], [7.6, 0.2], [7.0, -2.8], [4.6, -5.2]], "lift": 0.1},
			{"ramp": "hair", "round": 5.75, "shape": [[-1.8, -9.8], [-8.4, -8.6], [-10.4, -2.6], [-8.6, 1.4], [-9.6, 6.4], [-5.8, 4.4], [-4.0, 9.4], [-2.6, 3.6], [-2.2, -1.0], [-1.0, -5.0]]},
			{"ramp": "hair", "round": 5.06, "shape": [[2.0, -10.6], [6.8, -8.2], [7.8, -3.4], [6.2, -1.0], [5.0, -3.0], [3.8, -1.2], [2.2, -3.4], [0.6, -8.0]], "lift": 0.1},
			{"ramp": "hair", "round": 6.8999999999999995, "shape": [[4.4, -9.8], [9.4, -15.6], [4.0, -13.4], [3.0, -20.6], [-0.6, -14.0], [-6.0, -18.4], [-5.8, -12.2], [-11.6, -12.0], [-7.4, -8.0], [-6.0, -5.0], [-3.4, -2.6], [-2.2, -0.4], [-0.6, -3.2], [1.0, -0.8], [2.4, -4.2], [4.0, -7.0]], "lift": 0.04},
			{"ramp": "hair", "flat": 0.95, "seam": false, "need": 0.4, "shape": [[-5.4, -7.4], [-3.4, -8.6], [-0.6, -8.0], [2.6, -8.6], [4.4, -7.4], [2.6, -7.2], [-0.4, -6.6], [-3.4, -7.4]], "round": 3.4499999999999997}]},
		# painted over the hair, or the fringe swallows them. Letters are single px: L lash, w white, D I i the eye from dark to light, h its spark, n nose, m mouth, b blush
		"eyes": {"on": "head", "parts": [
			{"stamp": ["bbb.....", ".bbbbb..", "LL..bbb.", "LLLLL...", ".LLLLLLL", "..wwDDDL", "..wwDDhh", "..wwIIhh", "..wIIII.", "...iiii."], "at": [-1.6, -1.6], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#6a0c14", "I": "#d82c24", "i": "#ff9a3c", "h": "#ffffff", "b": "#8a3418"}},
			{"stamp": ["...bbb", ".bbbb.", "bb..LL", "..LLLL", "LLLLL.", "wwDDL.", "wwDhh.", "wwIhh.", ".IIII.", ".iii.."], "at": [5.4, -1.6], "colours": {"L": "#1c1028", "w": "#ffffff", "D": "#6a0c14", "I": "#d82c24", "i": "#ff9a3c", "h": "#ffffff", "b": "#8a3418"}},
			{"stamp": ["n.", "nn"], "at": [4.7, 4.2], "colours": {"n": "#c8744c"}},
			{"stamp": ["mmmmmm", ".wwww."], "at": [2.4, 6.0], "colours": {"m": "#7a2424", "w": "#fff4ea"}}]},
		# armour, and what cooks in it
		"belly": {"on": "trunk", "parts": [{"folds": [[[[-20.7, -68.8], [-28.2, -32.0], [-20.7, 3.2]], 0.7, -0.4]], "ramp": "plate", "round": 28.5, "shape": [[-28.2, -72.0], [0.0, -76.8], [30.1, -72.0], [39.5, -57.6], [43.2, -35.2], [39.5, -11.2], [28.2, 6.4], [0.0, 10.4], [-28.2, 6.4], [-38.5, -11.2], [-41.4, -35.2], [-37.6, -57.6]]}]},
		"bands": {"on": "trunk", "parts": [
			{"ramp": "copper", "round": 4.8, "shape": [[-37.2, -61.6], [0.0, -66.4], [39.1, -61.6], [40.8, -55.2], [0.0, -60.0], [-39.5, -55.2]]},
			{"ramp": "copper", "round": 4.8, "shape": [[-38.5, -12.8], [0.0, -8.0], [39.9, -12.8], [37.0, -5.6], [0.0, -0.8], [-35.3, -5.6]]},
			{"lift": 0.3, "ramp": "iron", "round": 1.9, "shapes": [{"circle": [-28.2, -60.0, 1.9]}, {"circle": [-13.2, -62.4, 1.9]}, {"circle": [16.9, -62.1, 1.9]}, {"circle": [31.0, -60.0, 1.9]}, {"circle": [-26.3, -8.0, 1.9]}, {"circle": [-9.4, -5.6, 1.9]}, {"circle": [30.1, -7.7, 1.9]}]}]},
		"door": {"on": "trunk", "parts": [
			{"ramp": "iron", "round": 4.8, "shape": [[-5.6, -38.4], [11.3, -42.4], [30.1, -38.4], [33.8, -27.2], [29.1, -15.2], [11.3, -12.0], [-5.6, -15.2], [-10.3, -27.2]]},
			{"flat": 0.3, "ramp": "glow", "seam": false, "shape": [[-2.8, -35.2], [11.3, -38.4], [26.9, -35.2], [29.7, -27.2], [25.9, -18.4], [11.3, -15.7], [-2.8, -18.4], [-6.6, -27.2]]},
			{"flat": 0.85, "ramp": "glow", "seam": false, "shape": [[1.9, -18.1], [3.8, -27.2], [7.5, -23.2], [11.3, -32.0], [16.0, -22.4], [20.7, -28.0], [22.6, -18.7], [11.3, -16.8]]},
			{"ramp": "iron", "round": 1.9, "shapes": [[[1.9, -40.0], [4.7, -40.0], [4.7, -14.4], [1.9, -14.4]], [[10.3, -41.6], [13.2, -41.6], [13.2, -12.8], [10.3, -12.8]], [[18.8, -40.0], [21.6, -40.0], [21.6, -14.4], [18.8, -14.4]]]}]},
		"pipes": {"on": "trunk", "parts": [
			{"ramp": "copper", "round": 4.8, "shape": [[-32.0, -32.0], [-47.0, -33.6], [-51.7, -44.8], [-50.8, -73.6], [-40.4, -73.6], [-40.4, -46.4], [-37.6, -41.6], [-30.1, -40.0]]},
			{"ramp": "iron", "round": 2.8, "shape": [[-53.6, -78.4], [-37.6, -78.4], [-38.5, -72.0], [-52.6, -72.0]]}]}}}

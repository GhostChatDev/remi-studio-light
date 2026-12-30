extends RefCounted
## THE LOOK OF THE MUSICIAN (game/boss.gd): Vesper, a tall old horn player in a long plum coat, a mustard waistcoat, a flat hat and a grey beard.
## This is his character sheet: the colours below are all there are. See him: godot --headless -s kit/draw/tools/draw.gd -- body=game/boss_body.gd look=shots/boss.png
## Bake him after a change: the same with out=art/boss instead of look=.

const BODY: Dictionary = {
	"moves": DrwFoeMoves.ALL, "poses": DrwFoeMoves.POSES,
	"own_moves": GameBossMoves.ALL, "own_poses": GameBossMoves.POSES,
	"line": "#140c1c",
	"touch": "#fffaf0",
	"head_still": {"at": 4, "till": 30, "step": 45, "px": [0.16, 0.97], "lies": [-48, 66]},
	"bones": {
		"thigh": 31.05, "shin": 29.7, "upper": 20.25, "lower": 20.25,
		"neck": [0.81, -29.7], "shoulder_n": [-4.59, -24.84], "shoulder_f": [6.75, -25.11],
		"head": 13.5, "head_size": 1.2,
		"hip_n": [-4.05, 0.0], "hip_f": [4.59, -0.54], "grip": 14.85, "reach": 62.1},
	# Five colours each, dark to light: line, shadow, body, light, edge.
	"ramps": {
		"coat": ["#24102e", "#46204e", "#6e3468", "#a05a88", "#d898a8"],       # the long coat: plum
		"vest": ["#3c2418", "#7a4a1c", "#b87c24", "#e8b040", "#ffe08a"],       # waistcoat and hat band: mustard
		"shirt": ["#2c2c44", "#5c5c78", "#9494a8", "#ccccd4", "#f4f2ea"],      # shirt
		"legs": ["#120e20", "#241e38", "#3a3454", "#5a5478", "#8884a4"],       # trousers
		"boot": ["#10081c", "#22142a", "#3c2634", "#684448", "#b48c78"],       # shoes
		"skin": ["#4a2420", "#7a3e2c", "#a86040", "#d0885c", "#f0b484"],       # face and hands
		"hair": ["#2c2c44", "#54546c", "#86869a", "#bcbcc8", "#ececf0"],       # grey beard and hair
		"hat": ["#0c1420", "#182c38", "#28484e", "#44706c", "#7cac9c"],        # the flat hat
		"gold": ["#5a2a14", "#a0601c", "#d89c30", "#ffd458", "#fff4c0"]},      # the horn
	"order": ["under", "upper_f", "lower_f", "hand_f", "thigh_f", "foot_f", "shin_f", "trunk",
		"thigh_n", "foot_n", "shin_n", "tails", "coat", "collar", "head", "eyes", "hat", "weapon", "upper_n", "lower_n", "hand_n"],
	"cloth": {
		"tails": {"on": "trunk", "at": [-4.86, -2.16], "long": 45.9, "pieces": 2, "weight": 8.0, "out": [0.4, 1.0], "stiff": 0.5},
		"under": {"on": "trunk", "at": [2.7, -1.35], "long": 40.5, "pieces": 2, "weight": 8.0, "out": [0.8, 1.0], "stiff": 0.5}},
	"groups": {
		"tails": {"on": "tails", "parts": [{"ramp": "coat", "ribbon": [4.86, 8.1, 10.26], "round": 6.75, "folds": [[0.3, -0.45], [-0.45, -0.3]]}]},
		"under": {"on": "under", "parts": [{"ramp": "coat", "ribbon": [4.05, 6.48, 7.56], "round": 5.94, "lift": -0.35}]},
		"upper": {"on": "upper", "parts": [{"ramp": "coat", "limb": [5.27, 4.46, 0.41], "round": 3.51}]},
		"lower": {"on": "lower", "parts": [
			{"ramp": "coat", "limb": [4.46, 4.86, 0.0], "round": 3.51},
			{"ramp": "shirt", "round": 2.43, "shape": [[9.72, -4.86], [12.96, -4.73], [12.96, 4.73], [9.72, 4.86]]}]},
		"hand": {"on": "hand", "parts": [{"ramp": "skin", "round": 2.7, "shape": [[-2.97, -2.43], [2.7, -2.43], [3.51, -0.54], [2.97, 1.89], [-2.7, 2.43]], "lift": 0.25}]},
		"thigh": {"on": "thigh", "parts": [{"ramp": "legs", "limb": [5.8, 4.46, 0.68], "round": 4.32}]},
		"foot": {"on": "foot", "parts": [{"ramp": "boot", "round": 3.51, "shape": [[-4.32, -4.05], [2.16, -4.32], [6.21, -1.89], [9.99, 0.0], [10.8, 3.92], [-4.05, 3.92], [-4.86, 0.54]], "lift": 0.08}]},
		"shin": {"on": "shin", "parts": [
			{"ramp": "legs", "round": 3.78, "shape": [[-2.7, -4.05], [4.05, -4.59], [12.15, -3.92], [12.15, 3.24], [3.51, 3.92], [-2.7, 4.05]]},
			{"ramp": "boot", "round": 3.51, "shape": [[9.99, -4.19], [1, 1, -3.51], [1, 1, 3.51], [9.99, 3.78]]},
			{"ramp": "shirt", "round": 2.43, "shape": [[8.1, -5.4], [11.88, -5.54], [11.88, 5.13], [8.1, 5.0]], "lift": 0.1}]},
		"trunk": {"on": "trunk", "parts": [
			{"ramp": "skin", "round": 3.24, "shape": [[-2.7, -37.8], [4.86, -37.8], [5.13, -25.65], [-2.7, -25.65]], "lift": -0.12},
			{"ramp": "shirt", "round": 5.94, "shape": [[-6.21, -27.68], [5.94, -28.35], [8.64, -20.25], [6.21, -9.45], [7.29, 0.0], [7.56, 5.13], [0.81, 6.21], [-6.48, 4.59], [-5.94, -9.45]]},
			{"ramp": "vest", "round": 4.86, "shape": [[-5.13, -20.25], [5.94, -21.6], [7.56, -9.45], [6.75, 0.81], [-4.86, 0.81]], "lift": 0.08},
			{"ramp": "gold", "round": 1.62, "shapes": [{"circle": [4.59, -13.5, 1.35]}, {"circle": [4.59, -6.75, 1.35]}]}]},
		"coat": {"on": "trunk", "parts": [
			{"ramp": "coat", "round": 6.21, "shape": [[-8.64, -25.65], [-2.16, -29.7], [2.16, -28.35], [1.89, -18.9], [-0.81, -9.45], [0.54, 2.7], [-3.24, 4.86], [-9.45, 3.24], [-7.02, -9.45], [-8.91, -17.55]], "folds": [[[[-2.7, -20.25], [-4.05, -4.05]], 0.6, -0.4]]},
			{"ramp": "coat", "round": 2.97, "shape": [[7.02, -27.0], [10.26, -21.6], [8.37, -9.45], [10.53, 4.05], [7.29, 4.32], [5.94, -9.45], [7.29, -18.9]], "lift": 0.15}]},
		"collar": {"on": "trunk", "parts": [{"ramp": "vest", "round": 2.7, "shape": [[1.62, -28.89], [7.56, -29.43], [6.21, -23.49], [3.78, -21.06], [2.7, -25.11]], "lift": 0.1}]},
		"head": {"on": "head", "parts": [
			{"ramp": "skin", "round": 4.05, "shape": [[-6.21, -5.94], [9.18, -6.21], [9.99, -0.81], [12.96, 3.24], [10.26, 4.32], [9.45, 7.56], [7.29, 9.32], [2.7, 9.45], [-0.81, 8.37], [-4.05, 5.94], [-5.94, 2.7]], "lift": 0.5},
			{"ramp": "skin", "round": 2.16, "shape": [[-5.94, 0.0], [-2.97, -0.54], [-2.56, 3.24], [-4.59, 4.59], [-6.21, 2.7]], "lift": 0.1},
			{"ramp": "hair", "round": 3.24, "shape": [[-2.7, -8.1], [-10.8, -6.75], [-11.61, 0.0], [-8.64, 5.4], [-6.21, 0.54], [-4.05, -2.7]]},
			{"ramp": "hair", "round": 2.97, "shape": [[1.62, 7.29], [6.21, 6.21], [10.26, 6.48], [11.34, 10.8], [8.1, 17.01], [4.86, 12.15], [1.89, 9.99]], "lift": 0.2},
			{"ramp": "hair", "round": 1.62, "shape": [[4.59, 5.94], [10.8, 5.13], [11.34, 7.02], [4.86, 7.56]], "lift": 0.3}]},
		"eyes": {"on": "head", "parts": [
			{"stamp": ["LLLL", ".wDD"], "at": [0.81, -0.54], "colours": {"L": "#bcbcc8", "w": "#ffffff", "D": "#140c1c"}},
			{"stamp": ["mm"], "at": [5.94, 8.1], "colours": {"m": "#4a2420"}}]},
		"hat": {"on": "head", "parts": [
			{"ramp": "hat", "round": 5.4, "shape": [[-10.26, -6.21], [-9.45, -15.66], [-5.4, -17.55], [0.0, -15.66], [5.94, -17.82], [10.26, -15.12], [11.07, -6.21]]},
			{"ramp": "vest", "round": 2.16, "shape": [[-10.26, -9.45], [10.94, -9.99], [11.07, -6.21], [-10.26, -5.94]], "lift": 0.1},
			{"ramp": "hat", "round": 2.43, "shape": [[-15.66, -6.75], [14.85, -7.56], [18.09, -5.13], [15.66, -3.78], [-15.93, -3.51]], "lift": 0.14}]},
		# the horn: mouthpiece at the hand, a long tube, the bell turned up
		"weapon": {"on": "weapon", "parts": [
			{"ramp": "boot", "round": 2.16, "shape": [[-12.15, -1.62], [-4.05, -1.89], [-4.05, 1.89], [-12.15, 1.62]]},
			{"ramp": "gold", "round": 3.78, "shape": [[-4.05, -2.7], [27.0, -4.05], [40.5, -4.59], [44.55, -8.1], [45.9, -13.5], [42.66, -20.25], [62.64, -22.95], [60.21, -10.8], [58.05, -0.81], [51.3, 5.94], [41.85, 7.56], [27.0, 4.59], [-4.05, 2.7]], "lift": 0.2},
			{"ramp": "gold", "round": 1.89, "shape": [[42.66, -20.25], [62.64, -22.95], [60.48, -18.09], [44.55, -16.2]], "lift": -0.45},
			{"ramp": "shirt", "round": 1.35, "shapes": [{"circle": [8.1, -3.51, 1.89]}, {"circle": [17.55, -4.32, 1.89]}, {"circle": [27.0, -4.86, 1.89]}]}]}}}

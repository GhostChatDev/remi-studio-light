extends TestKit
## PicBake, PicInk and PicEye: the same pack gives the same sheet twice; a pixel hero has hard edges, few colours and a dark line round him, stands
## on the floor, and crawls no more than the drawn hero of kit draw. His eye is the same in every picture, his face has the colours of his skin.
## A real ActHero wears the sheet.

const CLIPS: Array[String] = ["idle", "run", "jump", "sword_1", "sword_final"]

var pack: PicPack


func run() -> void:
	pack = PicPack.open(PicPaper.make("user://paper/sorrel"))
	var made := PicBake.bake(pack, {"clips": ["idle", "sword_1"]})
	var again := PicBake.bake(PicPack.open(PicPaper.home("user://paper/sorrel")), {"clips": ["idle", "sword_1"]})
	check(made.image.get_data() == again.image.get_data() and JSON.stringify(made.json) == JSON.stringify(again.json), "baked twice: the same px and the same places")
	var start := Time.get_ticks_msec()
	made = PicBake.bake(pack, {"clips": CLIPS})
	var n := 0
	for clip: String in made.json.clips:
		for phase: String in made.json.clips[clip]:
			n += made.json.clips[clip][phase].size()
	print("TIME: %d pictures of 72 px in %.1f s" % [n, (Time.get_ticks_msec() - start) / 1000.0])
	_px(made)
	_still()
	_face("one with a plain eye", pack, 2)
	_face("one with a dark line round everything, white eyes and a red cape", PicPack.open(PicPaper.make("user://paper/lined", {"line": 0.8, "white": true, "add": {"cape": {"at": [-3, -16]}}})), 3)
	var blind := PicBake.bake(PicPack.open(PicPaper.make("user://paper/blind", {"without": ["eye"]})), {"clips": ["turn"]})
	check(made.notes.is_empty() and blind.problems.is_empty() and blind.notes.size() == 1 and "\"eye\": [x, y]" in blind.notes[0], "no eye found: he is baked without one, and one line says it: %s" % [blind.notes])
	var painted := PicBake.bake(pack, {"painted": 150.0, "clips": ["sword_1"]})
	var tones := {}
	for a in _alphas(painted.image):
		tones[a] = true
	check(painted.problems.is_empty() and tones.size() > 8 and int(painted.json.height_px) == 150, "the painted one has soft edges")
	check(PicBake.bake(PicPack.open("res://no/such")).problems.size() == 1, "no pack: it says so, and nothing breaks")
	await _worn(made)


static func _alphas(image: Image) -> PackedInt32Array:
	var out := PackedInt32Array()
	for c in image.get_data().to_int32_array():
		out.append(c >> 24 & 255)
	return out


func _px(made: Dictionary) -> void:
	var alphas := {}
	for a in _alphas(made.image):
		alphas[a] = true
	check(alphas.keys().size() == 2 and alphas.has(0) and alphas.has(255), "every pixel is there or not there")
	check(made.json.palette.size() >= 12 and made.json.palette.size() <= PicInk.STUFFS * PicInk.TONES + 2, "%d colours in ramps" % made.json.palette.size())
	var open := 0
	var edge := 0
	var tall := 0
	var off := 0
	for clip: String in made.json.clips:
		for phase: String in made.json.clips[clip]:
			for f: Array in made.json.clips[clip][phase]:
				var cell: Image = made.image.get_region(Rect2i(f[0], f[1], f[2], f[3]))
				if clip == "idle":
					tall = maxi(tall, f[5])
					off = maxi(off, absi(int(f[5]) - int(f[3])))
				for y in cell.get_height():
					for x in cell.get_width():
						var c := cell.get_pixel(x, y)
						if c.a > 0.0 and (x == 0 or x == cell.get_width() - 1 or y == 0 or cell.get_pixel(x - 1, y).a == 0.0 or cell.get_pixel(x + 1, y).a == 0.0):
							edge += 1
							open += int(c.get_luminance() > 0.12 and y < f[5] - 1)
	check(open == 0 and edge > 1000, "a dark line goes round him: %d of %d px of his edge are light" % [open, edge])
	check(absi(tall - 73) <= 3, "he is as tall as was asked: %d px with his line" % tall)
	check(off <= 1, "he stands on the floor: %d px off" % off)
	check(made.json.strides.has("run") and made.json.ways.has("sword_1") and made.json.points.idle.loop[0].has("hand"), "strides, way of the blade and points for the rules and the feel")


## What goes away in one picture and is back in the next is a flicker. Hard pixels that move have some; the drawn hero of kit draw sets the measure.
func _still() -> void:
	var shape := PicShape.make(pack, 72.0)
	var ink := PicInk.new(shape)
	var drawn := DrwBody.open("res://kit/draw/bodies/drw_winder.gd")
	var paper := Vector2i(220, 130)
	var feet := Vector2(100, 110)
	for clip: Array in [["idle", 3], ["run", 1]]:
		var mine := PicBake.take_of(shape, DrwMoves.move(clip[0])).stances
		var other := DrwTake.of(drawn, DrwMoves.move(clip[0])).stances
		var shots: Array[PackedInt32Array] = []
		var others: Array[PackedInt32Array] = []
		for i in range(0, mine.size(), clip[1]):
			shots.append(ink.picture(shape.lay(mine[i]), paper, feet).get_data().to_int32_array())
			others.append(drawn.paint(other[i], paper, feet, "all").image().get_data().to_int32_array())
		var a := _flicker(shots)
		var b := _flicker(others)
		check(a > 0.0 and a < b * 1.35, "%s: he crawls about as little as a drawn hero: %.1f %% of his pixels flicker, %.1f %% of the drawn one" % [clip[0], a, b])


## The eye is a stamp: the same pixels in every step, and round it only skin. Before, a third of the face changed from step to step.
func _face(who: String, of: PicPack, wanted: int) -> void:
	var shape := PicShape.make(of, 72.0)
	var ink := PicInk.new(shape)
	var eye := ink.eye
	var painted: Vector2 = Vector2(4.15, -6.2) * PicPaper.U + of.pieces.head.from
	var off: float = (eye.at / eye._size * Vector2(of.pieces.head.image.get_size()) - painted).length() * of.scale_for(72.0)
	check(eye.found and off < 1.0, "%s: his eye is found, %.2f px off" % [who, off])
	check(eye.dark.size() + eye.light.size() == wanted, "it has %d pixels" % wanted)
	var kinds := {}
	var foreign := {}
	var changed := 0
	var steps := 0
	for clip: String in ["run", "idle", "sword_final"]:
		var last := PackedInt32Array()
		for s in PicBake.take_of(shape, DrwMoves.move(clip)).stances:
			var layers := shape.lay(s)
			var feet := Vector2(110, 118)
			var picture := ink.picture(layers, Vector2i(230, 134), feet)
			var now := picture.get_region(Rect2i(eye.seat(layers, feet)[1] - Vector2i(3, 2), Vector2i(7, 6))).get_data().to_int32_array()
			var shown := PackedInt32Array()
			for y in 3:
				for x in 3:
					var c := now[(y + 1) * 7 + x + 2]
					shown.append(int(c & 0xffffffff == ink.line) + 2 * int(c & 0xffffffff == ink._white))
					if shown[-1] == 0 and not c in ink.ramps[0]:
						foreign[[x - 1, y - 1, Color8(c & 255, c >> 8 & 255, c >> 16 & 255).to_html()]] = clip
			var arm: PackedVector2Array = s.lines.upper_n
			if arm[0].y - arm[1].y > 0.0:                      # with an arm before his face it may be hidden
				last = PackedInt32Array()
				continue
			kinds[shown] = kinds.get(shown, 0) + 1
			if not last.is_empty():
				steps += 1
				for i in now.size():
					changed += int(now[i] != last[i])
			last = now
	var part := 100.0 * changed / (steps * 42)
	var one: Array = Array(kinds.keys()[0])
	check(kinds.size() == 1 and one.count(1) == eye.dark.size() and one.count(2) == eye.light.size(), "%s: the same eye in all %d pictures: %s" % [who, steps, kinds])
	check(foreign.is_empty(), "%s: round his eye there is only skin, no other pixel %s" % [who, foreign])
	check(part < 5.0, "%s: his face is calm: %.1f %% of it change from step to step" % [who, part])


static func _flicker(shots: Array[PackedInt32Array]) -> float:
	var flicker := 0
	var all := 0
	for k in range(1, shots.size() - 1):
		for i in shots[k].size():
			if shots[k][i] != 0:
				all += 1
				flicker += int(shots[k - 1][i] == shots[k + 1][i] and shots[k][i] != shots[k - 1][i])
	return 100.0 * flicker / maxi(all, 1)


func _worn(made: Dictionary) -> void:
	SprBake.save(made, "user://pic_px")
	var sheet := SprSheet.open("user://pic_px")
	var hero := ActHero.new()
	hero.set_feel(ActFeel.preset("pixel480"))
	var bits := [0]
	hero.control = func() -> int: return bits[0]
	var stage := Node2D.new()
	root.add_child(stage)
	stage.add_child(ActMap.make(range(12).map(func(_i: int) -> String: return ".".repeat(90)) + ["#".repeat(90)], 16))
	stage.add_child(hero)
	hero.place(Vector2(300, 192))
	var skin := SprSkin.wear(hero, sheet)
	var seen := {}
	for t: Array in [[0, 10], [ActInput.RIGHT, 30], [0, 20], [ActInput.JUMP, 20], [0, 40], [ActInput.ATTACK, 3], [0, 30], [ActInput.DOWN, 10], [ActInput.DOWN | ActInput.ATTACK, 3], [0, 60]]:
		bits[0] = t[0]
		for i in int(t[1]):
			await physics_frame
			seen[hero.state().clip] = true
	check(sheet.problems.is_empty() and sheet.missing.is_empty() and ["run", "jump", "sword_1", "sword_final"].all(func(c: String) -> bool: return seen.has(c)), "a real hero wears it: runs, jumps, cuts, last blow: %s, missing %s" % [seen.keys(), sheet.missing])
	check(skin.look_points().has("hand") and skin.look_body() != null, "and the feel knows his hand")
	stage.free()

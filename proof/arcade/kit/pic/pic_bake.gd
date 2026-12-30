class_name PicBake
extends RefCounted
## Bakes the hero of a pack with all his moves into a sheet for SprSheet: a pixel hero, or painted pictures for a slow machine. Needs no screen.
## Once, when the game is built:
##   godot --headless -s kit/pic/tools/hero.gd -- pack=res://art/hero out=art/hero_px pixel=72
## and in the game:  SprSkin.wear(hero, SprSheet.open("res://art/hero_px"))      with ActFeel.preset("pixel480")
##   var made := PicBake.bake(PicPack.open("res://art/hero"), {"pixel": 72});  SprBake.save(made, "res://art/hero_px")
## Words of `how`: "pixel": height in px of a pixel hero, or "painted": height in px of a painted one; "clips": ["idle", "run"] (all if left out);
## "moves" and "poses": a library of your own in place of DrwMoves. The JSON is that of DrwBake, so blade light, feet and feel fit.

const WIDE: int = 1024                 # of the sheet of a pixel hero
const WIDEST: int = 4096
const HIGHEST: int = 8192              # what every graphics card takes
const SEEN: float = 2.0                # px of a hero of 72 px: moved so far, he gets a new picture


## {"image", "json"} for SprBake.save, "problems": what is wrong, and "notes": what one should know, in plain words.
static func bake(pack: PicPack, how: Dictionary = {}) -> Dictionary:
	if not pack.is_whole():
		return {"image": null, "json": {}, "problems": pack.problems, "notes": pack.notes}
	var hard: bool = not how.has("painted")
	var tall := float(how.get("pixel", 72.0) if hard else how.painted)
	var moves: Dictionary = how.get("moves", DrwMoves.ALL)
	var poses: Dictionary = how.get("poses", DrwMoves.POSES)
	var shape := PicShape.make(pack, tall)
	var json := {"height_px": roundi(tall), "begins": true, "clips": {}, "times": {}, "ways": {}, "points": {}, "steps": {}, "strides": {}}
	var jobs: Array[Dictionary] = []
	var places: Array[Array] = []                  # [clip, phase] of each picture
	for clip: String in how.get("clips", moves.keys()):
		var move := DrwMove.make(moves[clip], poses, moves)
		var take := take_of(shape, move)
		json.steps[clip] = move.phases
		if move.stride > 0.0:
			json.strides[clip] = snappedf(move.stride * shape.body.leg_px(), 0.01)
		var spans := take.spans()
		for phase: String in spans:
			var from: int = spans[phase][0]
			var when := []
			var marks := []
			for step in take.shown:
				if step < from or step >= from + int(spans[phase][1]):
					continue
				var before := move.place(step - 1) if step > from else [phase, -0.0]
				when.append(snappedf(lerpf(before[1], move.place(step)[1], 0.5) if step > from else 0.0, 0.0001))
				marks.append(DrwBake._written(shape.points(take.stances[step])))
				jobs.append(take.stances[step])
				places.append([clip, phase])
			(json.times.get_or_add(clip, {}) as Dictionary)[phase] = when
			(json.points.get_or_add(clip, {}) as Dictionary)[phase] = marks
		if move.contact >= 0.0:
			json.ways[clip] = _way(shape, move)
	var ink := PicInk.new(shape) if hard else null
	var book := PicRaster.Book.new(shape, 3) if not hard else null
	var cuts: Array[Array] = []                    # [image, place of the feet in it]
	cuts.resize(jobs.size())
	var work := func(i: int) -> void: cuts[i] = _picture(shape, jobs[i], ink, book)
	# The first one alone: Godot 4.7 remembers at the first run of a sum with untyped numbers what they were, and crashes now and then when two threads do that at once.
	if jobs.size() > 0:
		work.call(0)
	if jobs.size() > 1:
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(i: int) -> void: work.call(i + 1), jobs.size() - 1, -1, true))
	return _pack(cuts, places, json, WIDE if hard else WIDEST).merged({"notes": ink.notes if hard else []})


## The way of the blade for SprSmear, as DrwBake writes it, with this weapon above the floor.
static func _way(shape: PicShape, move: DrwMove) -> Array:
	var out := []
	for i in range(-20, 21):
		var u := i / 20.0
		var s := shape.stance(move, move.contact * (1.0 + u) if u < 0.0 else move.contact + u * maxi(move.phases.active - 1, 1))
		out.append([u, snappedf(s.tip.x, 0.1), snappedf(s.tip.y, 0.1), snappedf(s.hand_n.x, 0.1), snappedf(s.hand_n.y, 0.1)])
	return out


## A move played by this hero, with his cloth: which steps get a picture of their own, and the stance of each.
static func take_of(shape: PicShape, move: DrwMove) -> DrwTake:
	var take := DrwTake.new()
	take.move = move
	for turn in 2 if move.round_ else 1:           # a loop begins with the last step before it
		var last: Dictionary = take.stances[-1] if not take.stances.is_empty() else {}
		take.stances = []
		for i in move.length:
			last = shape.stance(move, i, last)
			take.stances.append(last)
	PicChain.hang(shape, take.stances, move)
	take._choose(SEEN * shape.tall / 72.0, true)
	return take


static func _picture(shape: PicShape, s: Dictionary, ink: PicInk, book: PicRaster.Book) -> Array:
	var layers := shape.lay(s)
	var low := Vector2(-4, -4)
	var high := Vector2(4, 4)
	for l in layers:
		for p in l.points:
			low = low.min(p)
			high = high.max(p)
	var feet := -low.floor() + Vector2(4, 4)
	var paper := Vector2i(high.ceil() + feet) + Vector2i(4, 4)
	var image: Image
	if ink != null:
		image = ink.picture(layers, paper, feet)
	else:
		var r := PicRaster.new(book, paper.x, paper.y, feet, book.cells)
		r.draw(layers)
		image = r.painted()
	var used := image.get_used_rect()
	return [image.get_region(used), Vector2i(feet) - used.position]


## Equal pictures once, all of them on shelves.
static func _pack(cuts: Array[Array], places: Array[Array], json: Dictionary, wide: int) -> Dictionary:
	var known := {}
	var unique: Array[Image] = []
	var which := PackedInt32Array()
	var colours := {}
	for cut in cuts:
		var data: PackedByteArray = cut[0].get_data()
		var key := "%s %s" % [cut[0].get_size(), data.hex_encode().md5_text() if data.size() < 200000 else str(hash(data))]
		if not known.has(key):
			known[key] = unique.size()
			unique.append(cut[0])
			if wide == WIDE:
				for c in data.to_int32_array():
					colours[c] = true
		which.append(known[key])
	var packed := SprBake.pack(unique, wide)
	for i in cuts.size():
		var r: Rect2i = packed.rects[which[i]]
		(json.clips.get_or_add(places[i][0], {}) as Dictionary).get_or_add(places[i][1], []).append([r.position.x, r.position.y, r.size.x, r.size.y, cuts[i][1].x, cuts[i][1].y])
	colours.erase(0)
	if wide == WIDE:
		json.palette = []
		for c: int in colours:
			json.palette.append(Color8(c & 255, c >> 8 & 255, c >> 16 & 255).to_html(false))
	var out := {"image": packed.image, "json": json, "problems": []}
	if packed.image.get_height() > HIGHEST:
		out.problems.append("the sheet is %d px high, more than %d: bake fewer clips or a smaller hero, or let him move live with PicSkin" % [packed.image.get_height(), HIGHEST])
	return out

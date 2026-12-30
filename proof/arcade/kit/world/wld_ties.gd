class_name WldTies
extends RefCounted
## What a string is tied to, and what an unseen ledge lies on. Nothing hangs from the air: there must be something painted within REACH px.
##   WldTies.loose(ground, book)              -> ["line 48: the string ... ends in the air at 1120 ..."]
##   WldTies.held(at, ground, book, pages)    -> is something painted near this point? pages: {} for the pictures it has opened, the same one for each question

const REACH: float = 20.0


static func loose(ground: WldGround, book: WldBook) -> Array[String]:
	var out: Array[String] = []
	var pages := {}
	for s: Dictionary in ground.level.strings:
		for at: Vector2 in [s.a, s.b]:
			if s.kind == "washing" and float(ground.stands(at.x, at.y)) - at.y < WldStrings.POLE:      # it has a pole of its own there
				continue
			if not held(at, ground, book, pages):
				out.append("line %d: the string ends in the air at %d, %d px up. Move this end onto a roof, a lamp post or a tree" % [s.line, int(at.x), int(ground.level.base - at.y)])
	for b: Dictionary in ground.boards:                                    # what carries her without being drawn must lie on something that is
		if b.wears != "unseen":
			continue
		for part: float in [0.15, 0.5, 0.85]:
			var x := lerpf(b.from, b.to, part)
			var y: float = b.line[int(x) - b.from]
			if not held(Vector2(x, y), ground, book, pages):
				out.append("the unseen ledge from %d to %d: nothing is painted under her feet at %d, %d px up. Lay it on the roof, the bough or the cart that carries her" % [b.from, b.to, int(x), int(ground.level.base - y)])
				break
	return out


static func held(at: Vector2, ground: WldGround, book: WldBook, pages: Dictionary) -> bool:
	if at.x < 0.0 or at.x > ground.level.wide:                             # it goes on outside of the place
		return true
	if float(ground.top(at.x)) - at.y < REACH:
		return true
	for b: Dictionary in ground.boards:
		if b.wears != "unseen" and at.x > b.from - REACH and at.x < b.to + REACH:
			var y: float = b.line[clampi(int(at.x) - b.from, 0, b.line.size() - 1)]
			if at.y > y - REACH and at.y < y + WldMaker.DECK + REACH:
				return true
	var side := -1.0 if book.data.get("light", {}).get("side", "left") == "right" else 1.0
	var known := {}
	for p: Dictionary in book.list("props"):
		known[p.id] = p
	var times := {}
	for t: Dictionary in ground.level.things:
		if not known.has(t.id):
			continue
		var p := WldBook.version(known, t.id, int(times.get(t.id, 0)))
		times[t.id] = int(times.get(t.id, 0)) + 1
		if t.lane == "front" or String(p.get("file", "")) == "":
			continue
		var on: Vector2 = (at - WldMaker.foot(t, ground, book.list("props"), side)) * Vector2((-1.0 if t.flip else 1.0) * side, 1.0) / t.size + Vector2(p.foot[0], p.foot[1])
		if Rect2(0, 0, p.box[2], p.box[3]).grow(REACH / t.size).has_point(on) and _painted(book, p, on, REACH / t.size, pages):
			return true
	return false


static func _painted(book: WldBook, p: Dictionary, on: Vector2, r: float, pages: Dictionary) -> bool:
	if not pages.has(p.file):
		pages[p.file] = WldBook._image(book.folder.path_join(p.file))
	var img: Image = pages[p.file]
	if img == null:
		return true                                                        # no picture, nothing to say
	for y in range(int(maxf(on.y - r, 0.0)), int(minf(on.y + r, p.box[3] - 1.0)) + 1, 2):
		for x in range(int(maxf(on.x - r, 0.0)), int(minf(on.x + r, p.box[2] - 1.0)) + 1, 2):
			if Vector2(x, y).distance_to(on) <= r and img.get_pixel(int(p.box[0]) + x, int(p.box[1]) + y).a > 0.5:
				return true
	return false

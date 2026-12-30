class_name WldSee
extends RefCounted
## Looks at a place as a player would, and says in plain sentences what is wrong with it:
##   WldSee.check(level, ground, book)          -> ["..."]   holes, walls, ledges out of reach, things that float, the same thing again, memory; no screen needed
##   WldSee.stands_out(with, without, where)    -> {"by", "words"}   two pictures, one without the figure: does it stand out?
##   WldSee.seen(with, without, free, free_without, where)   -> 0 to 1   the same two, and once more without what stands before the play: how much of the figure is left?
##   WldSee.gone(who, ground, x)                -> ""  or  "fell into the hole at 2100", for somebody who stood at x and may be freed by now

const TALL: float = 240.0            # px of the hero
const JUMPS: float = 1.55            # body heights she jumps for sure
const FAR: float = 2.6               # body heights a jump carries her
const ROOM_MB: float = 90.0
const WEAK: float = 0.085            # difference in brightness, 0 to 1, under which a figure is lost
const FAINT: float = 0.13
const SOLID: Array[String] = ["arch", "rock", "tower", "pillar", "crate", "barrel"]
const OUT: float = 110.0             # px the ground may lie deeper under the side of such a thing
const HIDDEN: float = 0.70           # less than this of a figure is seen: something stands before it


static func check(ground: WldGround, book: WldBook) -> Array[String]:
	var out: Array[String] = []
	_holes(ground, out)
	_ledges(ground, out)
	_things(ground, book, out)
	out.append_array(WldTies.loose(ground, book))
	var mb := book.bytes / 1048576.0
	if mb > ROOM_MB:
		out.append("The pictures need %.0f MB on the graphics card, %.0f are the limit. Paint fewer or smaller things, or leave out a layer" % [mb, ROOM_MB])
	return WldPlace.once(out)


static func _holes(ground: WldGround, out: Array[String]) -> void:
	var last := -1
	var on := ground.stands(4, -WldGround.NOTHING) < WldGround.NOTHING
	if ground.stands(ground.spawn("P").x, -WldGround.NOTHING) >= WldGround.NOTHING:
		out.append("The start at %d is over a hole" % int(ground.spawn("P").x))
	if not on:
		last = 0
	for x in range(8, ground.level.wide - 4, 8):
		var here := ground.stands(x, -WldGround.NOTHING) < WldGround.NOTHING
		if on and not here:
			last = x
		elif here and not on:
			var wide := x - last
			var carried: bool = ground.level.spots.get("carrier", []).any(func(s: Array) -> bool: return s[0] > last and s[0] < x)      # at: carrier 2300   something takes her across
			if wide > FAR * TALL and not carried:
				out.append("The hole from %d to %d is %d px wide. She jumps %d px: put a ledge into it, or make it narrower" % [last, x, wide, int(FAR * TALL)])
			elif wide < 40:
				out.append("There is a crack of %d px in the ground line at %d. Let the next ground begin where the last one ends" % [wide, last])
		on = here
	if not on:
		out.append("The ground ends at %d, but the place is %d wide" % [last, ground.level.wide])
	for p: Dictionary in ground.pieces:
		for i in p.points.size() - 1:
			var a: Vector2 = p.points[i]
			var b: Vector2 = p.points[i + 1]
			if absf(b.y - a.y) > absf(b.x - a.x) * WldGround.LEAN and absf(b.y - a.y) > JUMPS * TALL:
				out.append("The wall at %d is %d px high, she jumps %d px. Put a ledge beside it, or make it lower" % [int(a.x), int(absf(b.y - a.y)), int(JUMPS * TALL)])


static func _ledges(ground: WldGround, out: Array[String]) -> void:
	for b: Dictionary in ground.boards:
		var y: int = b.line[0]
		var reach := false
		for x in range(maxi(b.from - 300, 0), mini(b.to + 300, ground.level.wide), 24):
			var under := ground.stands(x, y + 8)
			reach = reach or under < WldGround.NOTHING and under - y < JUMPS * TALL
			var top_ := ground.stands(x, -WldGround.NOTHING)
			reach = reach or (x < b.from or x > b.to) and top_ < WldGround.NOTHING and top_ - y < JUMPS * TALL
		if not reach:
			out.append("Nobody can jump onto the ledge from %d to %d: it lies %d px or more over what is under it. Lower it, or put one between" % [b.from, b.to, int(JUMPS * TALL)])


static func _things(ground: WldGround, book: WldBook, out: Array[String]) -> void:
	var known := {}
	for p: Dictionary in book.list("props"):
		known[p.id] = p
	var seen: Array = []
	var times := {}
	var side := -1.0 if book.data.get("light", {}).get("side", "left") == "right" else 1.0
	for t: Dictionary in ground.level.things:
		if not known.has(t.id):
			out.append("line %d: there is no thing \"%s\"" % [t.line, t.id])
			continue
		var nth: int = times.get(t.id, 0)
		times[t.id] = nth + 1
		var one := WldBook.version(known, t.id, nth)
		_stilts(ground, t, one, side, out)
		_edges(ground, t, one, side, out)
		var kind: String = known[t.id].get("kind", t.id)
		if (t.up != 0.0 or t.down < -4.0) and kind != "bough":                 # a bough hangs in the air by its nature
			var foot: float = ground.level.base - t.up + t.down
			var under := minf(ground.stands(t.x, foot - 12.0), ground.water(t.x))
			if kind in ["boat", "lily"]:
				under = ground.water(t.x)
			if kind == "steps":                                                 # they begin at the deck and reach down with their posts
				foot += float(one.box[3]) - float(one.foot[1])
			if under - foot > 26.0:
				out.append("line %d: the thing \"%s\" floats %s over the ground. Take up= away, or set it lower" % [t.line, t.id, "%d px" % int(under - foot) if under < WldGround.NOTHING else "over a hole, with nothing at all"])
		var wide: float = one.box[2] * t.size
		if wide > 260.0:
			for o: Array in seen:
				if o[0] == one.id and absf(o[1] - t.x) < 1300.0 and o[2] == t.flip and absf(o[3] - t.size) < 0.12:
					out.append("line %d: the same \"%s\" stands at %d and at %d, both in one picture. Turn one with flip, or change its size" % [t.line, t.id, int(o[1]), int(t.x)])
			seen.append([one.id, t.x, t.flip, t.size])
	for l: Vector2 in ground.level.lamps:
		if ground.stands(l.x, l.y) - l.y > 520.0:
			out.append("The light at %d hangs %d px over the ground, nobody is lit by it" % [int(l.x), int(ground.stands(l.x, l.y) - l.y)])


## Each stilt of a house has to end under the ground or under the water that is before it.
static func _stilts(ground: WldGround, t: Dictionary, one: Dictionary, side: float, out: Array[String]) -> void:
	var foot: float = ground.level.base - t.up + t.down if t.up != 0.0 else float(ground.top(t.x)) + t.down
	for q: Array in one.get("posts", []):
		var x: float = t.x + q[0] * t.size * (-1.0 if t.flip else 1.0) * side
		if x < 0.0 or x > ground.level.wide:
			continue
		var stands := ground.stands(x, foot - 60.0)
		var under := minf(stands if stands < WldGround.NOTHING else ground.top(x), ground.water(x))
		var ends: float = foot + q[1] * t.size
		if ends < minf(under, ground.level.deep) - 4.0:
			out.append("line %d: a stilt of \"%s\" at %d ends %s. Set the house lower (down=), or give it ground or water there" % [t.line, t.id, int(x), "%d px over the ground" % int(under - ends) if under < WldGround.NOTHING else "over a hole"])
			return


## What stands on the ground with its middle must not stick out over a hole or a wall with its side.
static func _edges(ground: WldGround, t: Dictionary, one: Dictionary, side: float, out: Array[String]) -> void:
	if t.up != 0.0 or t.lane == "far" or not one.get("kind", "") in SOLID:
		return
	var foot: float = float(ground.top(t.x)) + t.down
	for q: Array in one.get("low", []):
		var x: float = t.x + q[0] * t.size * (-1.0 if t.flip else 1.0) * side
		if x > 0.0 and x < ground.level.wide and minf(ground.stands(x, foot - 60.0), 1e6) - foot > OUT:
			out.append("line %d: \"%s\" at %d sticks out over the edge at %d, there it hangs in the air. Move it %d px" % [t.line, t.id, int(t.x), int(x), int(absf(x - t.x)) / 2])
			return


## What became of somebody who stood at x: "" when all is well.
static func gone(who: Variant, ground: WldGround, x: float) -> String:
	if is_instance_valid(who) and who.position.y < ground.level.deep + 60.0:
		return ""
	var hole := -1
	for d in range(0, ground.level.wide, 8):
		for at: float in [x + d, x - d]:
			if hole < 0 and at >= 0.0 and at <= ground.level.wide and ground.stands(at, -WldGround.NOTHING) >= WldGround.NOTHING:
				hole = int(at)
	while hole > 0 and ground.stands(hole - 1, -WldGround.NOTHING) >= WldGround.NOTHING:
		hole -= 1
	return "fell into the hole at %d" % (hole - 1) if hole >= 0 else "is not there any more"


static func bright(c: Color) -> float:
	return c.r * 0.299 + c.g * 0.587 + c.b * 0.114


## where: the part of the picture in which the figure stands.
static func stands_out(with: Image, bare: Image, where: Rect2i) -> Dictionary:
	var r := where.intersection(Rect2i(Vector2i.ZERO, with.get_size()))
	if r.size.x < 8 or r.size.y < 8:
		return {"by": 0.0, "words": "is not in the picture"}
	var step := 4
	var cols := r.size.x / step
	var rows := r.size.y / step
	var on := PackedByteArray()
	on.resize(cols * rows)
	var ring := 0.0
	var many := 0
	var inside := 0.0
	var own := 0
	for y in rows:
		for x in cols:
			var at := r.position + Vector2i(x, y) * step
			var a := with.get_pixelv(at)
			var b := bare.get_pixelv(at)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.10:
				on[y * cols + x] = 1
				inside += bright(a)
				own += 1
	if own < 30:
		return {"by": 0.0, "words": "can't be seen there, something stands before it"}
	var apart := 0.0                                             # px by px along the rim: also a figure as bright as the mean can be seen by its light and dark parts
	var rim := 0
	for y in range(1, rows - 1):
		for x in range(1, cols - 1):
			var i := y * cols + x
			if on[i] == 1 and (on[i - 1] == 0 or on[i + 1] == 0 or on[i - cols] == 0):
				var at := r.position + Vector2i(x, y) * step
				apart += absf(bright(with.get_pixelv(at)) - bright(bare.get_pixelv(at)))
				rim += 1
			elif on[i] == 0:
				for d: Vector2i in [Vector2i(5, 0), Vector2i(-5, 0), Vector2i(0, 5), Vector2i(3, 3), Vector2i(-3, 3)]:
					var q := Vector2i(x, y) + d
					if q.x >= 0 and q.x < cols and q.y >= 0 and q.y < rows and on[q.y * cols + q.x] == 1:
						ring += bright(bare.get_pixelv(r.position + Vector2i(x, y) * step))
						many += 1
						break
	var mean := inside / own
	var around := ring / maxi(many, 1)
	var by := maxf(absf(mean - around), apart / maxi(rim, 1) * 0.8)
	var side := "lighter" if mean > around else "darker"
	var words := "stands out well (%.2f, %s than what is behind)" % [by, side]
	if by < WEAK:
		words = "is lost before the background (%.2f). Give the place more veil (a higher number at veil: in place.txt), take what stands behind away, or move a lamp there" % by
	elif by < FAINT:
		words = "can be seen, but only just (%.2f). A higher number at veil: in place.txt, or a lamp, helps" % by
	return {"by": by, "words": words, "figure": mean, "around": around}


## How much of a figure is left behind what stands before the play. Four pictures: with and without the figure, then the same without the front things.
static func seen(with: Image, bare: Image, free: Image, free_bare: Image, where: Rect2i) -> float:
	var r := where.intersection(Rect2i(Vector2i.ZERO, with.get_size()))
	var all := 0
	var left := 0
	for y in range(r.position.y, r.end.y, 4):
		for x in range(r.position.x, r.end.x, 4):
			var own := _apart(free.get_pixel(x, y), free_bare.get_pixel(x, y))
			if own > 0.10:
				all += 1
				left += int(_apart(with.get_pixel(x, y), bare.get_pixel(x, y)) > own * 0.45)
	return float(left) / all if all > 0 else 1.0


static func _apart(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)

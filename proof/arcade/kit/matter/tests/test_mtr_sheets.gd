extends TestKit
## The painted sheets: six outlines that are told apart as black shapes, four pictures that run round without a jump, a skin that closes up, pieces that make up the whole crust.

const STEP: int = 4                        # px between two places that are looked at
const SHAPE: Vector2i = Vector2i(128, 44)  # places of a blade that are compared: as many for a small sheet as for a large one (a game may paint its own, mtr_make.py --size)


func run() -> void:
	var shapes := {}
	for id in MtrMatter.ORDER:
		var m := MtrMatter.open(id)
		check(m != null and m.sheet != null and m.skin != null, "%s is there" % id)
		if m == null:
			continue
		check(m.tones.size() == 5 and _lighter(m.tones), "%s: five tones from dark to light" % id)
		var i := _image(m.sheet)
		check(Vector2(i.get_size()) == m.size, "%s: the sheet is as large as its text says: %s" % [id, i.get_size()])
		_four(id, m, i)
		_rim(id, m, i)
		shapes[id] = _shape(i, m.part("blade"))
		_crust(id, m, i)
		_closes(id, _image(m.skin))
		check((m.rects.bits as Array).size() == 4 and (m.rects.sprout as Array).size() == 3, "%s: four small things, three that stand out of the arm" % id)
	for a: String in shapes:
		for b: String in shapes:
			if a < b:
				var apart := 0
				var all_ := 0
				for k in (shapes[a] as PackedByteArray).size():
					apart += int(shapes[a][k] != shapes[b][k])
					all_ += int(shapes[a][k] + shapes[b][k] > 0)
				check(apart > all_ * 0.25, "%s and %s are two black shapes: %d of 100 places differ" % [a, b, 100 * apart / maxi(all_, 1)])
	check(MtrMatter.names().slice(0, 6) == MtrMatter.ORDER, "the six come first: %s" % [MtrMatter.names()])


func _image(t: Texture2D) -> Image:
	var i := t.get_image()
	if i.is_compressed():
		i.decompress()
	return i


func _lighter(t: Array[Color]) -> bool:
	return range(4).all(func(k: int) -> bool: return t[k].get_luminance() < t[k + 1].get_luminance())


func _shape(i: Image, r: Rect2) -> PackedByteArray:
	var out := PackedByteArray()
	for y in SHAPE.y:
		for x in SHAPE.x:
			out.append(int(i.get_pixelv(Vector2i(r.position + Vector2(x, y) / Vector2(SHAPE) * r.size)).a > 0.5))
	return out


func _apart(i: Image, a: Rect2, b: Rect2) -> float:
	var sum := 0.0
	var n := 0
	for y in range(0, int(a.size.y), STEP):
		for x in range(0, int(a.size.x), STEP):
			var p := i.get_pixel(int(a.position.x) + x, int(a.position.y) + y)
			var q := i.get_pixel(int(b.position.x) + x, int(b.position.y) + y)
			if p.a + q.a > 0.1:
				n += 1
				sum += absf(p.a - q.a) + absf(p.r * p.a - q.r * q.a) + absf(p.g * p.a - q.g * q.a) + absf(p.b * p.a - q.b * q.a)
	return sum / maxi(n, 1)


func _four(id: String, m: MtrMatter, i: Image) -> void:
	var d: Array[float] = []
	for k in 4:
		d.append(_apart(i, m.part("blade", k), m.part("blade", k + 1)))
	var usual := (d[0] + d[1] + d[2]) / 3.0
	check(d.min() > 0.0005, "%s: four unlike pictures of the blade" % id)
	check(d[3] < usual * 1.6 + 0.01, "%s: the last goes over into the first like all others: %.3f, usual %.3f" % [id, d[3], usual])


## Clear all round: no picture bleeds into the next.
func _rim(id: String, m: MtrMatter, i: Image) -> void:
	var worst := 0.0
	for word: String in ["blade", "grown", "puff", "lump", "sprout", "bits"]:
		for n in ((m.rects[word] as Array).size() if m.rects[word] is Array else 1):
			var r := Rect2i(m.part(word, n))
			for k in range(0, r.size.x, 2):
				worst = maxf(worst, maxf(i.get_pixel(r.position.x + k, r.position.y).a, i.get_pixel(r.position.x + k, r.end.y - 1).a))
			for k in range(0, r.size.y, 2):
				worst = maxf(worst, maxf(i.get_pixel(r.position.x, r.position.y + k).a, i.get_pixel(r.end.x - 1, r.position.y + k).a))
	check(worst < 0.06, "%s: every picture is clear at its rim: %.2f" % [id, worst])


func _crust(id: String, m: MtrMatter, i: Image) -> void:
	if m.feel.breaks.way != "pieces":
		check((m.rects.burst as Array).size() == 4 and m.pieces.is_empty(), "%s does not break in pieces: it has four pictures of how it lets go" % id)
		return
	check(m.pieces.size() >= 7 and m.pieces.size() <= 13, "%s: %d pieces" % [id, m.pieces.size()])
	var whole := 0
	var open := 0
	var r := m.part("grown")
	var at := Vector2(110, 158) * m.px                            # the point that was struck, on the picture of the whole
	var step := maxi(roundi(STEP * 2 * m.px), 1)
	for y in range(0, int(r.size.y), step):
		for x in range(0, int(r.size.x), step):
			if i.get_pixel(int(r.position.x) + x, int(r.position.y) + y).a < 0.3:
				continue
			whole += 1
			var hit := false
			for p in m.pieces:
				var q: Vector2 = Vector2(x, y) - at - (p.home as Vector2) * 300.0 * m.px + (p.at as Rect2).size * 0.5
				if Rect2(Vector2.ONE * m.px, (p.at as Rect2).size - Vector2.ONE * 2.0 * m.px).has_point(q) and i.get_pixelv(Vector2i((p.at as Rect2).position + q)).a > 0.15:
					hit = true
					break
			open += int(not hit)
	check(whole > 200 and open < whole * 0.05, "%s: its pieces make up the whole crust: %d of %d places are bare" % [id, open, whole])


## The step over the seam is none that is not somewhere inside as well.
func _closes(id: String, i: Image) -> void:
	var w := i.get_width()
	var h := i.get_height()
	for along: bool in [true, false]:
		var n := w if along else h
		var steps := PackedFloat32Array()
		for k in n:
			var sum := 0.0
			for q in range(0, h if along else w, 4):
				sum += _far(i.get_pixel(k, q), i.get_pixel((k + 1) % n, q)) if along else _far(i.get_pixel(q, k), i.get_pixel(q, (k + 1) % n))
			steps.append(sum)
		var seam := steps[n - 1]
		steps.remove_at(n - 1)
		check(seam <= Array(steps).max() * 1.1, "%s: its skin closes up %s the arm: %.2f at the seam, up to %.2f elsewhere" % [id, "along" if along else "round", seam, Array(steps).max()])


func _far(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)

class_name PicInk
extends RefCounted
## Makes a pixel hero out of the painted pieces: hard pixels, a small palette in ramps, a dark line of one pixel round him.
##   var ink := PicInk.new(shape)                                     PicShape.make(pack, 72.0); some seconds, once for a hero
##   ink.picture(shape.lay(s), Vector2i(280, 214), Vector2(140, 168)) -> Image        size of the paper, where the feet are
##   ink.ramps                                                        his colours: for each stuff four tones, dark to light
##   ink.notes                                                        what it could not find, in plain words
## Every piece is sorted into stuffs and tones ONCE, lying flat. A picture only asks which of them lie under a pixel. So a fold stays on its
## place on the coat when he moves, and he crawls no more than a hero drawn by kit draw. Palette: made from his pictures, nothing to choose.
## His skin is the first of the stuffs, and his eye is a stamp of its own: PicEye.

const CELLS: int = 4                   # for a pixel, each way
const STUFFS: int = 8                  # ramps at most: skin, hair, cloth, leather, metal ...
const TONES: int = 4
const PLACES: Array[float] = [0.05, 0.32, 0.72, 0.96]      # which part of a stuff is darker than each tone
const APART: float = 0.095             # lightness from one tone to the next, at least
const NEED: int = 7                    # covered cells of 16 that make a pixel; a weapon needs less: it must not break
const NEED_THIN: int = 5
const DARKER: float = 0.80             # light under which a part is one tone darker, over which one tone lighter
const LIGHTER: float = 1.13
const SIDES: Dictionary = {"upper": "arm", "lower": "arm", "hand": "arm", "thigh": "leg", "shin": "leg", "foot": "leg"}
const EYE: int = 250                   # labels of their own
const EYE_WHITE: int = 251
const DARK: float = 0.34               # a line is so dark, or darker
const BROAD: int = 6                   # cells: what is dark and so broad is no line
const NEAR: float = 0.008              # on his head and his hands a colour so near to his skin is his skin
const SAME: float = 0.006              # so near, light and all, is skin on another piece too
const BARE: float = 0.25               # of a piece: with so much of that it is a bare arm; his boots and his red cape are not
const NONE: int = 255

var shape: PicShape
var book: PicRaster.Book
var ramps: Array[PackedInt32Array] = []
var notes: Array[String] = []
var line: int = Color("#160d20").to_abgr32()
var eye: PicEye
var _white: int                        # of his eye
var _label: PackedByteArray            # for each px of the book: stuff * TONES + tone
var _light: PackedFloat32Array         # and how light it is, as OKLab
var _bare: Dictionary = {}             # piece -> 0: no skin on it, 1: some, 2: his head, his hands
var _means: Array[Vector3] = []        # lightness, a, b of a stuff; the first is his skin
var _limits: Array[PackedFloat32Array] = []


func _init(of: PicShape) -> void:
	shape = of
	book = PicRaster.Book.new(shape, CELLS)
	_label.resize(book.pixels.size())
	_label.fill(NONE)
	_light.resize(book.pixels.size())
	var labs := {}
	for p: PicPack.Piece in book.places:
		labs[p] = _soft(p)
	var head: PicPack.Piece = shape.pack.pieces.head
	eye = PicEye.new(head, _picture(head), CELLS, shape.tall / 72.0)
	if not eye.found:
		notes.append("%s: I found no eye on his head, so he has none. If he should have one, write \"eye\": [x, y] at the head piece in pack.json, in px of its picture" % shape.pack.folder)
	_white = colour(Vector3(maxf(eye.white.x, 0.88), eye.white.y, eye.white.z)).to_abgr32()
	for p: PicPack.Piece in labs:
		_bare[p] = _skin_on(p, labs[p])
	_sort(labs)
	for p: PicPack.Piece in book.places:
		_name(p, labs[p])


# --- his colours ------------------------------------------------------------------------------------------------------------------

func _picture(p: PicPack.Piece) -> Image:
	var place: Array = book.places[p]
	return book.image.get_region(Rect2i(0, place[0], place[1], place[2]))


## The colour of a piece as OKLab, without what is finer than a pixel and without its dark lines: what stuff is it? x < 0: nothing there.
## How light it is, lines and all, goes into _light: which tone is it?
func _soft(p: PicPack.Piece) -> PackedVector3Array:
	var image := _picture(p)
	var w := image.get_width()
	var h := image.get_height()
	var first: int = int(book.places[p][0]) * book.wide
	var out := PackedVector3Array()
	out.resize(w * h)
	image.fix_alpha_edges()
	for plain: bool in [false, true]:
		if plain:
			_without_lines(image)
		var soft := image.duplicate()
		soft.resize(maxi(ceili(w * 0.8 / CELLS), 2), maxi(ceili(h * 0.8 / CELLS), 2), Image.INTERPOLATE_LANCZOS)
		soft.resize(w, h, Image.INTERPOLATE_CUBIC)
		for y in h:
			for x in w:
				var there := (book.pixels[first + y * book.wide + x] >> 24 & 255) > 127
				var c := lab(soft.get_pixel(x, y)) if there else Vector3(-1, 0, 0)
				out[y * w + x] = c
				if not plain:
					_light[first + y * book.wide + x] = c.x
	return out


## A thin dark line takes the colour of what is beside it. What is dark and broad stays: black hair, black boots.
static func _without_lines(image: Image) -> void:
	var w := image.get_width()
	var h := image.get_height()
	var dark := PackedByteArray()
	dark.resize(w * h)
	for y in h:
		for x in w:
			dark[y * w + x] = int(lab(image.get_pixel(x, y)).x < DARK)
	var broad := PackedByteArray()
	broad.resize(w * h)
	var square := range(BROAD * BROAD).map(func(i: int) -> int: return i / BROAD * w + i % BROAD)
	for y in range(0, h - BROAD + 1):
		for x in range(0, w - BROAD + 1):
			if square.all(func(i: int) -> bool: return dark[y * w + x + i] == 1):
				for i: int in square:
					broad[y * w + x + i] = 1
	var line_ := {}                                            # with its soft edge, which is half its colour
	for i in w * h:
		if dark[i] and not broad[i]:
			for n: int in [i, i - 1, i + 1, i - w, i + w]:
				if n >= 0 and n < w * h and not broad[n]:
					line_[n] = true
	for i: int in line_:
		dark[i] = 1
	var lines := line_.keys()
	while not lines.is_empty():
		var left := []
		var filled := {}
		for i: int in lines:
			var sum := Color(0, 0, 0, 0)
			var n := 0
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(i % w, i / w) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and not dark[q.y * w + q.x]:
					sum += image.get_pixelv(q)
					n += 1
			if n > 0:
				filled[i] = sum / n
			else:
				left.append(i)
		for i: int in filled:
			image.set_pixel(i % w, i / w, filled[i])
			dark[i] = 0
		if filled.is_empty():
			return
		lines = left


## Finds the stuffs: colours that lie together, whatever their light. The first is his skin, each next one the farthest from all before.
func _sort(labs: Dictionary) -> void:
	var some := PackedVector3Array()
	var lights := PackedFloat32Array()
	var bare := PackedByteArray()
	for p: PicPack.Piece in labs:
		var all: PackedVector3Array = labs[p]
		var place: Array = book.places[p]
		for i in range(0, all.size(), 7):
			if all[i].x >= 0.0:
				some.append(all[i])
				bare.append(_bare[p])
				lights.append(_light[(int(place[0]) + i / int(place[1])) * book.wide + i % int(place[1])])
	var mean := Vector3.ZERO
	for c in some:
		mean += c
	_means = [eye.skin if eye.found else mean / maxf(some.size(), 1.0)]
	while _means.size() < STUFFS * 2:
		var far := -1.0
		var next := Vector3.ZERO
		for i in range(0, some.size(), 3):
			var d := INF
			for m in _means:
				d = minf(d, _off(some[i], m))
			if d > far:
				far = d
				next = some[i]
		if far < 0.0012:
			break
		_means.append(next)
	_settle(some, bare, 4)
	while _means.size() > STUFFS:
		_join_two(some, bare)
	_settle(some, bare, 4)
	for k in _means.size():
		_ramp(k, some, lights, bare)


## Every stuff goes to the middle of its px; his skin stays what it is, a speck is no stuff. Returns how many px each has.
func _settle(some: PackedVector3Array, bare: PackedByteArray, turns: int) -> PackedInt32Array:
	var many := PackedInt32Array()
	for turn in turns:
		var sums := PackedVector3Array()
		sums.resize(_means.size())
		many.resize(_means.size())
		many.fill(0)
		for i in some.size():
			var k := _stuff(some[i], bare[i])
			sums[k] += some[i]
			many[k] += 1
		for k in range(_means.size() - 1, 0 if eye.found else -1, -1):
			if many[k] < some.size() * 0.004 and _means.size() > 1:
				_means.remove_at(k)
				many.remove_at(k)
			else:
				_means[k] = sums[k] / maxi(many[k], 1)
	return many


## The two stuffs that are least missed as two become one: they are near to each other, or one of them is small.
func _join_two(some: PackedVector3Array, bare: PackedByteArray) -> void:
	var many := _settle(some, bare, 1)
	var least := INF
	var pair := [_means.size() - 2, _means.size() - 1]
	for a in _means.size():
		for b in range(a + 1, _means.size()):
			if a == 0 and eye.found:                           # nothing goes into his skin
				continue
			var cost := _off(_means[a], _means[b]) * many[a] * many[b] / maxf(many[a] + many[b], 1.0)
			if cost < least:
				least = cost
				pair = [a, b]
	_means[pair[0]] = _means[pair[0]].lerp(_means[pair[1]], float(many[pair[1]]) / maxi(many[pair[0]] + many[pair[1]], 1))
	_means.remove_at(pair[1])


## Four tones of a stuff, taken from what is there, pulled apart until one tells them; shadows lean to violet, lights to yellow.
func _ramp(k: int, some: PackedVector3Array, lights: PackedFloat32Array, bare: PackedByteArray) -> void:
	var own: Array[Vector3] = []
	for i in some.size():
		if _stuff(some[i], bare[i]) == k:
			own.append(Vector3(lights[i], some[i].y, some[i].z))
	own.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	var at: Array[Vector3] = []
	for t in TONES:
		var middle := int(PLACES[t] * (own.size() - 1))
		var sum := Vector3.ZERO
		var n := 0
		for i in range(maxi(middle - own.size() / 12, 0), mini(middle + own.size() / 12 + 1, own.size())):
			sum += own[i]
			n += 1
		at.append(sum / maxi(n, 1))
	var limits := PackedFloat32Array()
	for t in TONES - 1:
		limits.append((at[t].x + at[t + 1].x) * 0.5)
	_limits.append(limits)
	var middle := (at[1].x + at[2].x) * 0.5
	var ramp := PackedInt32Array()
	for t in TONES:
		var step := t - 1.5
		var light := middle + signf(step) * maxf(absf(at[t].x - middle) * 1.15, absf(step) * APART)
		var c := Vector3(clampf(light, 0.14 + 0.05 * t, 0.985), at[t].y * 1.18, at[t].z * 1.18)
		c += Vector3(0, 0.010, -0.022) * maxf(-step, 0.0) + Vector3(0, 0.0, 0.006) * maxf(step, 0.0)
		ramp.append(colour(c).to_abgr32())
	ramps.append(ramp)


## How much skin is on a piece: see _bare.
func _skin_on(p: PicPack.Piece, labs: PackedVector3Array) -> int:
	if not eye.found or p.on in ["head", "hand"]:
		return 2
	var all := 0
	var like := 0
	for c in labs:
		if c.x >= 0.0:
			all += 1
			like += int((c - eye.skin).length_squared() < SAME)
	return int(like > all * BARE and p.on not in ["cloth", "weapon"])


## The stuff a colour belongs to. `bare`: as in _bare.
func _stuff(c: Vector3, bare: int) -> int:
	var first := int(eye.found and bare == 0 and _means.size() > 1)
	if eye.found and bare == 2 and _off(c, _means[0]) < NEAR:
		return 0
	var best := first
	var least := INF
	for k in range(first, _means.size()):
		var d := _off(c, _means[k])
		if d < least:
			least = d
			best = k
	return best


static func _off(a: Vector3, b: Vector3) -> float:
	var d := (a - b) * Vector3(0.42, 1.0, 1.0)
	return d.length_squared()


## Writes stuff and tone on every px of a piece.
func _name(p: PicPack.Piece, labs: PackedVector3Array) -> void:
	var place: Array = book.places[p]
	var w: int = place[1]
	for i in labs.size():
		var to := (int(place[0]) + i / w) * book.wide + i % w
		if labs[i].x < 0.0:
			continue
		var on_eye := p.name == "head" and eye.covers(i % w, i / w)
		var k := 0 if on_eye else _stuff(labs[i], _bare[p])
		var t := 0
		while t < TONES - 1 and (eye.skin.x if on_eye else _light[to]) >= _limits[k][t]:
			t += 1
		_label[to] = k * TONES + t


# --- a picture --------------------------------------------------------------------------------------------------------------------

func picture(layers: Array[PicShape.Layer], paper: Vector2i, feet: Vector2) -> Image:
	var r := PicRaster.new(book, paper.x, paper.y, feet, CELLS)
	r.hard = true
	var seat := eye.seat(layers, feet)
	layers = seat[0]
	r.draw(layers)
	var w := paper.x
	var h := paper.y
	var low := feet
	var high := feet
	for l in layers:
		for q in l.points:
			low = low.min(q + feet)
			high = high.max(q + feet)
	var box := Rect2i(Vector2i(low.floor()) - Vector2i(2, 2), Vector2i((high - low).ceil()) + Vector2i(5, 5)).intersection(Rect2i(1, 1, w - 2, h - 2))
	var names := PackedByteArray()                             # of each pixel
	var parts := PackedByteArray()
	names.resize(w * h)
	names.fill(NONE)
	parts.resize(w * h)
	var groups := PackedInt32Array([0])                        # arm, leg, trunk ...: only between two of them a line is drawn
	var known := {}
	var thin := PackedByteArray([0])
	for l in layers:
		var word: String = str(SIDES[l.mesh.kind]) + l.mesh.side if SIDES.has(l.mesh.kind) else "body" if l.mesh.kind in ["head", "trunk"] else l.mesh.part
		groups.append(known.get_or_add(word, known.size() + 1))
		thin.append(int(l.mesh.kind == "weapon"))
	var cw := w * CELLS
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			_pixel(r, (y * cw + x) * CELLS, cw, y * w + x, names, parts, thin)
	_join(names, box, w)
	var head := PicShape.head_of(layers) + 1
	for set_: Array in [[eye.dark, EYE], [eye.light, EYE_WHITE]]:
		for at: Vector2i in set_[0]:
			at += seat[1]
			var i := at.y * w + at.x
			if box.has_point(at) and names[i] != NONE and parts[i] == head:
				names[i] = set_[1]
	var pixels := PackedInt32Array()
	pixels.resize(w * h)
	for y in range(box.position.y, box.end.y):
		for i in range(y * w + box.position.x, y * w + box.end.x):
			var near := 0                                      # the nearest part that touches this pixel
			var any := false
			for n: int in [i - 1, i + 1, i - w, i + w]:
				if names[n] != NONE:
					any = true
					near = maxi(near, parts[n])
			if names[i] == NONE:
				pixels[i] = line if any and y < feet.y else 0          # he stands on the floor, not on a line
			elif names[i] >= EYE:
				pixels[i] = line if names[i] == EYE else _white
			else:
				var seam := near > parts[i] and groups[near] != groups[parts[i]]
				pixels[i] = ramps[names[i] / TONES][0 if seam else names[i] % TONES]
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, pixels.to_byte_array())


## The part most of the cells belong to, its commonest stuff, and the mean tone of that.
func _pixel(r: PicRaster, first: int, cw: int, to: int, names: PackedByteArray, parts: PackedByteArray, thin: PackedByteArray) -> void:
	var count := {}
	var all := 0
	for row in CELLS:
		for i in range(first + row * cw, first + row * cw + CELLS):
			if r.there[i] >= 0:
				count[r.part[i]] = count.get(r.part[i], 0) + 1
				all += 1
	if all < NEED_THIN:
		return
	var best := 0
	for id: int in count:
		if best == 0 or count[id] > count[best] or count[id] == count[best] and id > best:
			best = id
	if all < NEED and not thin[best]:
		return
	var stuffs := {}
	var tones := {}
	var lit := 0.0
	for row in CELLS:
		for i in range(first + row * cw, first + row * cw + CELLS):
			if r.there[i] < 0 or r.part[i] != best:
				continue
			var name := _label[r.there[i]]
			if name == NONE:
				continue
			var k := name / TONES
			stuffs[k] = stuffs.get(k, 0) + 1
			tones[k] = tones.get(k, 0) + name % TONES
			lit += r.light[i]
	if stuffs.is_empty():
		return
	var stuff := -1
	for k: int in stuffs:
		if stuff < 0 or stuffs[k] > stuffs[stuff] or stuffs[k] == stuffs[stuff] and k < stuff:
			stuff = k
	parts[to] = best
	lit /= count[best]
	var tone := roundi(float(tones[stuff]) / stuffs[stuff] - 0.01) + int(lit > LIGHTER) - int(lit < DARKER)
	names[to] = stuff * TONES + clampi(tone, 0, TONES - 1)


## A pixel that is like none of its four neighbours becomes like most of them.
func _join(names: PackedByteArray, box: Rect2i, w: int) -> void:
	for turn in 2:
		for y in range(box.position.y, box.end.y):
			for i in range(y * w + box.position.x, y * w + box.end.x):
				var own := names[i]
				if own >= EYE or own == names[i - 1] or own == names[i + 1] or own == names[i - w] or own == names[i + w]:
					continue
				var often := {}
				for n: int in [i - 1, i + 1, i - w, i + w]:
					if names[n] < EYE:
						often[names[n]] = often.get(names[n], 0) + 1
				var best := -1
				for k: int in often:
					if best < 0 or often[k] > often[best] or often[k] == often[best] and absi(k - own) < absi(best - own):
						best = k
				if best >= 0:
					names[i] = best


# --- OKLab ------------------------------------------------------------------------------------------------------------------------

static func lab(c: Color) -> Vector3:
	var q := c.srgb_to_linear()
	var l := pow(maxf(0.4122214708 * q.r + 0.5363325363 * q.g + 0.0514459929 * q.b, 0.0), 1.0 / 3.0)
	var m := pow(maxf(0.2119034982 * q.r + 0.6806995451 * q.g + 0.1073969566 * q.b, 0.0), 1.0 / 3.0)
	var s := pow(maxf(0.0883024619 * q.r + 0.2817188376 * q.g + 0.6299787005 * q.b, 0.0), 1.0 / 3.0)
	return Vector3(0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s, 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)


static func colour(o: Vector3) -> Color:
	var l := pow(o.x + 0.3963377774 * o.y + 0.2158037573 * o.z, 3.0)
	var m := pow(o.x - 0.1055613458 * o.y - 0.0638541728 * o.z, 3.0)
	var s := pow(o.x - 0.0894841775 * o.y - 1.2914855480 * o.z, 3.0)
	var c := Color(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s, -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
	return c.clamp().linear_to_srgb()

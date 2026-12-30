class_name PicEye
extends RefCounted
## The eye of a pixel hero: a few pixels, the same in all his pictures. A face so small lives from it; sampled anew in each picture it would
## jump, blink and turn into a brow. PicInk uses it:
##   var eye := PicEye.new(piece, image, 4, 1.0)      the head, its picture with 4 px for each pixel of him, and his height by 72 px
##   var by := eye.seat(layers, feet)                 his head is moved by less than half a pixel: now the eye lies on whole pixels, from by[1]
##   layers = by[0]
##   for at in eye.dark: by[1] + at                   where to set it: the pupil; eye.light: the white beside it, if the picture has one
## Is it in the wrong place, say where:  "eye": [x, y]  at the head piece in pack.json, in px of the picture.

const WHITE: float = 0.10              # so much lighter than the skin is the white of an eye
const GREY: float = 0.075              # and no more colour than this
const PUPIL: float = 0.10              # so much darker than what is beside it is a pupil

var found: bool = false
var at: Vector2                        # its middle in px of `image`
var skin: Vector3                      # the colour round it, as OKLab
var white: Vector3                     # the brightest beside it
var dark: Array[Vector2i] = []         # its pixels, from its first one
var light: Array[Vector2i] = []
var _cells: int
var _size: Vector2
var _labs: PackedVector3Array          # x < 0: nothing there
var _w: int
var _h: int


func _init(piece: PicPack.Piece, image: Image, cells: int, large: float) -> void:
	_cells = cells
	_size = image.get_size()
	_w = image.get_width()
	_h = image.get_height()
	for y in _h:
		for x in _w:
			var c := image.get_pixel(x, y)
			_labs.append(PicInk.lab(c) if c.a > 0.9 else Vector3(-1, 0, 0))
	if piece.more.get("eye") is Array:
		at = Vector2(piece.more.eye[0], piece.more.eye[1]) * _size / Vector2(piece.image.get_size())
		found = true
	else:
		_search()
	skin = _round(at) if found else skin
	found = found and skin.x >= 0.0
	if not found:
		return
	var wide := maxi(roundi(large), 1)
	var high := maxi(roundi(large * 2.0), 1)
	for y in high:
		for x in wide:
			dark.append(Vector2i(x, y))
	var sides: Array[Vector3] = [_whitest(-1), _whitest(1)]
	var side := -1 if sides[0].x >= sides[1].x else 1
	white = sides[0] if side < 0 else sides[1]
	if white.x > skin.x + WHITE:
		for y in maxi(high / 2, 1):
			for x in wide:
				light.append(Vector2i(x + side * wide, y))


## The place on light skin in the front half of the face where a small dark spot has something lighter to both sides, below it, and above it
## before the brow comes. So it is no brow, no mouth, no line and no gap in his hair. White beside it makes sure of it.
func _search() -> void:
	var best := PUPIL
	var there := Vector2.ZERO
	for y in range(int(_h * 0.25), int(_h * 0.72)):
		for x in range(int(_w * 0.45), _w - _cells):
			var here := _mean(x, y)
			if here.x < 0.0:
				continue
			var ring := _round(Vector2(x, y))
			var stands := ring.x - here.x
			for side: int in [-1, 1]:
				var c := _mean(x + side * roundi(_cells * 1.1), y).x
				stands = minf(stands, (c if c >= 0.0 else _mean(x + side * roundi(_cells * 0.7), y).x) - here.x)      # near the edge of his face
			for k in 5:
				var q := Vector2(x, y) + Vector2.from_angle(PI * (0.25 + 0.125 * k)) * _cells * 2.0
				var c := _lab(int(q.x), int(q.y))
				stands = minf(stands, c.x - here.x) if c.x >= 0.0 else stands      # beyond the edge of his face there is nothing dark
			var above := -1.0
			for k in range(_cells, int(_cells * 2.5) + 1):
				above = maxf(above, _lab(x, y - k).x)
			if ring.x < 0.33 or minf(stands, above - here.x) < PUPIL:
				continue
			at = Vector2(x, y)
			stands += clampf(maxf(_whitest(-1).x, _whitest(1).x) - ring.x, 0.0, 0.15)
			if stands > best:
				best = stands
				found = true
				there = Vector2(x, y)
	at = there + Vector2(0.5, 0.5)


func _lab(x: int, y: int) -> Vector3:
	return _labs[y * _w + x] if x >= 0 and y >= 0 and x < _w and y < _h else Vector3(-1, 0, 0)


## The mean of a spot and its four neighbours; x < 0: it is not whole.
func _mean(x: int, y: int) -> Vector3:
	var sum := Vector3.ZERO
	for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
		var c := _lab(x + d.x, y + d.y)
		if c.x < 0.0:
			return c
		sum += c / 5.0
	return sum


## The usual colour round a spot, two pixels away: that of the middle one by lightness.
func _round(p: Vector2) -> Vector3:
	var all: Array[Vector3] = []
	for k in 16:
		var q := p + Vector2.from_angle(k * TAU / 16.0) * _cells * 2.0
		var c := _lab(int(q.x), int(q.y))
		if c.x >= 0.0:
			all.append(c)
	all.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	return all[all.size() / 2] if all.size() > 7 else Vector3(-1, 0, 0)


## The lightest grey beside the eye, to the left (-1) or to the right. x < 0: none.
func _whitest(side: int) -> Vector3:
	var out := Vector3(-1, 0, 0)
	for y in range(-_cells / 2, _cells / 2 + 1):
		for x in range(_cells / 2, _cells * 2):
			var c := _lab(int(at.x) + side * x, int(at.y) + y)
			if c.x > out.x and Vector2(c.y, c.z).length() < GREY:
				out = c
	return out


## Px of `image` that belong to the painted eye: there is skin under the stamp, not a rest of it.
func covers(x: int, y: int) -> bool:
	return found and absf(x + 0.5 - at.x) < _cells * 1.9 and absf(y + 0.5 - at.y) < _cells * 1.5


## [layers, first pixel of the eye]: his head and all that sits on it are moved by less than half a pixel. The other layers stay as they are.
func seat(layers: Array[PicShape.Layer], feet: Vector2) -> Array:
	var head := PicShape.head_of(layers)
	if not found or head < 0:
		return [layers, Vector2i.ZERO]
	var size := Vector2(dark[-1] + Vector2i.ONE) * 0.5
	var p := layers[head].place(at / _size) + feet - size
	var by := p.round() - p
	var out: Array[PicShape.Layer] = []
	for l in layers:
		if l.mesh.kind == "head" or l.mesh.piece.more.get("hangs", "") == "head":
			l = l.moved(by)
		out.append(l)
	return [out, Vector2i(p.round())]

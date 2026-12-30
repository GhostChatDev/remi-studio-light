class_name PicRaster
extends RefCounted
## Sets bent pieces on paper without a screen: for every cell of the paper which px of the hero's pictures lies there, and how light it is.
##   var book := PicRaster.Book.new(shape)                  all pictures of him side by side, once for each size
##   var raster := PicRaster.new(book, 420, 330, Vector2(200, 300), 3)      px of the picture, where the feet are, cells for each px
##   raster.draw(shape.lay(s))
##   raster.painted()                                       a picture with soft edges; PicInk makes a pixel hero of the same cells
## The same input gives the same picture, on every machine. May run in a thread of its own.

const DOTS: PackedFloat32Array = [0.03, 0.53, 0.16, 0.66, 0.78, 0.28, 0.91, 0.41, 0.22, 0.72, 0.09, 0.59, 0.97, 0.47, 0.84, 0.34]      # half clear: in so many of 4 x 4 cells


## All pictures of a hero in the size of the cells, one below the other.
class Book:
	var shape: PicShape
	var cells: int
	var wide: int = 1
	var pixels: PackedInt32Array           # RGBA, as PackedInt32Array of the bytes
	var places: Dictionary = {}            # piece -> [first row, width, height]
	var image: Image

	func _init(of: PicShape, cells_a_px: int) -> void:
		shape = of
		cells = cells_a_px
		var k := of.pack.scale_for(of.tall) * cells
		var pictures: Array[Image] = []
		for piece: PicPack.Piece in of.pictures:
			var p: Image = of.pictures[piece].duplicate()
			var size := (Vector2(p.get_size()) * k).round().max(Vector2(2, 2))
			p.resize(int(size.x), int(size.y), Image.INTERPOLATE_LANCZOS if k < 1.0 else Image.INTERPOLATE_BILINEAR)
			pictures.append(p)
			wide = maxi(wide, p.get_width())
		var high := 0
		for p in pictures:
			high += p.get_height()
		image = Image.create_empty(wide, high, false, Image.FORMAT_RGBA8)
		var y := 0
		for i in pictures.size():
			var p := pictures[i]
			image.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(0, y))
			places[of.pictures.keys()[i]] = [y, p.get_width(), p.get_height()]
			y += p.get_height()
		pixels = image.get_data().to_int32_array()


var book: Book
var size: Vector2i                     # in px
var cells: int
var feet: Vector2
var there: PackedInt32Array            # for each cell the px of the book, -1: nothing
var light: PackedFloat32Array
var part: PackedByteArray              # the number of the layer, from 1
var hard: bool = false                 # half clear counts as there or not there, without dots


func _init(of: Book, width: int, height: int, at: Vector2, cells_a_px: int = 0) -> void:
	book = of
	size = Vector2i(width, height)
	cells = cells_a_px if cells_a_px > 0 else of.cells
	feet = at
	there.resize(width * height * cells * cells)
	there.fill(-1)
	light.resize(there.size())
	part.resize(there.size())


func draw(layers: Array[PicShape.Layer]) -> void:
	for i in layers.size():
		var l := layers[i]
		var place: Array = book.places[l.mesh.piece]
		var points := Transform2D(0.0, Vector2.ONE * cells, 0.0, feet * cells) * l.points
		for t in range(0, l.mesh.indices.size(), 3):
			_triangle(points, l, l.mesh.indices[t], l.mesh.indices[t + 1], l.mesh.indices[t + 2], place, i + 1)


## One triangle, row by row. Everything on it changes evenly: u, v, light.
func _triangle(p: PackedVector2Array, l: PicShape.Layer, a: int, b: int, c: int, place: Array, number: int) -> void:
	var ab := p[b] - p[a]
	var ac := p[c] - p[a]
	var area := ab.cross(ac)
	if absf(area) < 0.01:
		return
	var w := size.x * cells
	var pw: int = place[1]
	var ph: int = place[2]
	var first: int = place[0] * book.wide
	var uv := l.mesh.uv
	var scale := Vector2(pw, ph)
	var ua := uv[a] * scale
	var ub := uv[b] * scale - ua
	var uc := uv[c] * scale - ua
	var lb := l.lights[b] - l.lights[a]
	var lc := l.lights[c] - l.lights[a]
	# how all of it changes from one cell to the next one to the right
	var bx := ac.y / area
	var cx := -ab.y / area
	var step := ub * bx + uc * cx
	var step_l := lb * bx + lc * cx
	for y in range(maxi(ceili(minf(p[a].y, minf(p[b].y, p[c].y)) - 0.5), 0), mini(floori(maxf(p[a].y, maxf(p[b].y, p[c].y)) - 0.5) + 1, size.y * cells)):
		var left := INF
		var right := -INF
		for e: Array in [[a, b], [b, c], [c, a]]:
			var q := p[e[0]]
			var r := p[e[1]]
			if (q.y <= y + 0.5) != (r.y <= y + 0.5):
				var x := q.x + (r.x - q.x) * (y + 0.5 - q.y) / (r.y - q.y)
				left = minf(left, x)
				right = maxf(right, x)
		var from := maxi(ceili(left - 0.5), 0)
		var to := mini(ceili(right - 0.5), w)
		if from >= to:
			continue
		var d := Vector2(from + 0.5, y + 0.5) - p[a]
		var kb := d.cross(ac) / area
		var kc := ab.cross(d) / area
		var at := ua + ub * kb + uc * kc
		var lit := l.lights[a] + lb * kb + lc * kc
		for i in range(y * w + from, y * w + to):
			var x := int(at.x)
			var v := int(at.y)
			if at.x >= 0.0 and at.y >= 0.0 and x < pw and v < ph:
				var px := first + v * book.wide + x
				var alpha := (book.pixels[px] >> 24) & 255
				if alpha > (127.0 if hard else DOTS[(i % w & 3) + (y & 3) * 4] * 255.0):
					there[i] = px
					light[i] = lit
					part[i] = number
			at += step
			lit += step_l


## The cells brought together: a picture with soft edges and the colours of the light.
func painted() -> Image:
	var bytes := PackedByteArray()
	var w := size.x * cells
	bytes.resize(there.size() * 4)
	for i in there.size():
		var px := there[i]
		if px < 0:
			continue
		var colour := book.pixels[px]
		var tone := PicShape.tone(light[i])
		bytes[i * 4] = mini(int((colour & 255) * tone.r), 255)
		bytes[i * 4 + 1] = mini(int((colour >> 8 & 255) * tone.g), 255)
		bytes[i * 4 + 2] = mini(int((colour >> 16 & 255) * tone.b), 255)
		bytes[i * 4 + 3] = 255
	var out := Image.create_from_data(w, size.y * cells, false, Image.FORMAT_RGBA8, bytes)
	if cells > 1:
		out.fix_alpha_edges()
		out.premultiply_alpha()
		out.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)          # the only one that takes the mean of all cells
		_straight(out)
	return out


## Takes the alpha out of the colours again.
static func _straight(image: Image) -> void:
	var bytes := image.get_data()
	for i in range(0, bytes.size(), 4):
		var a := bytes[i + 3]
		if a < 8:
			bytes[i + 3] = 0
		elif a < 255:
			for c in 3:
				bytes[i + c] = mini(bytes[i + c] * 255 / a, 255)
	image.set_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8, bytes)

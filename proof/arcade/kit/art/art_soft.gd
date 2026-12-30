class_name ArtSoft
extends RefCounted
## Small soft copies of the pictures of a place, a quarter as wide and as high: from them an art takes calm colours, clean outlines and where light goes over into shade.
## They are made once from the files of the place (nothing is read back from the graphics card) and are kept while the place is there.
##   var s := ArtSoft.of(place.book);  s.give(material, texture)        s.bytes: what they take on the graphics card

const PART: int = 4
const COARSE: int = 8                          # px of the picture for one px of the map of kinds
const GROWS: Array[String] = ["reeds", "flowers", "fern", "bush", "lily", "mushrooms", "ivy", "grass"]      # thin and tangled: an outline round every leaf of it would be a heap of worms
const WILD: Array[String] = ["roots", "dead_tree"]                                                     # it does not move in the wind, but nobody has built it

static var _all: Dictionary = {}              # folder and size -> ArtSoft

var book: WldBook
var bytes: int = 0
var _names: Dictionary = {}                   # texture -> its file, or its files with commas between them
var _paint: Dictionary = {}                   # that name -> soft copy
var _light: Dictionary = {}
var _kinds: Dictionary = {}                   # that name -> what stands there: red built by hands, green herbs and reeds


static func of(b: WldBook) -> ArtSoft:
	var key := "%s %d" % [b.folder, b.get_instance_id()]
	if not _all.has(key):
		_all.clear()                          # one place at a time
		var s := ArtSoft.new()
		s.book = b
		for file: String in b._done:
			if b._done[file] != null:
				s._names[b._done[file]] = file
		_all[key] = s
	return _all[key]


static func forget() -> void:
	_all.clear()


## The soft copies that belong to a picture: {"soft", "light", "kinds"}; empty when it is not one of the place.
func copies(of_paint: Texture2D) -> Dictionary:
	if of_paint == null or not _names.has(of_paint):
		return {}
	var file: String = _names[of_paint]
	if not _paint.has(file):
		var files := Array(file.split(","))
		_paint[file] = _small(_row(files), true)
		_kinds[file] = _map(files)
		_light[file] = _small(_row(files.map(func(f: String) -> String: return f.get_basename() + "_light." + f.get_extension())), false)
	return {"soft": _paint[file], "light": _light[file], "kinds": _kinds[file]}


## Which part of a picture shows something built and which something that grows thin and tangled, by the words of place.json.
func _map(files: Array) -> ImageTexture:
	var size := Vector2i(2, 2)
	var all := Color.BLACK
	var parts: Array = []
	for d: Dictionary in book.list("layers"):
		if files[0] in d.get("files", []) and book.num(d, "wind", 0.0) > 0.5:
			all = Color(0, 1, 0)
	if files[0] == String(book.data.get("grass", {}).get("file", "")):
		all = Color(0, 1, 0)
	if files[0] == String(book.data.get("hangs", {}).get("file", "")):
		all = Color(1, 0, 0)
	for p: Dictionary in book.list("props"):
		if p.file == files[0]:
			parts.append([Rect2(p.box[0], p.box[1], p.box[2], p.box[3]), Color(float(is_built(p)), float(String(p.kind) in GROWS), 0)])
	var ground: Dictionary = book.data.get("ground", {})
	if files[0] == String(ground.get("file", "")):
		for i in (ground.strips as Array).size():
			parts.append([Rect2(0, i * float(ground.high), ground.wide, ground.high), Color(float(ground.strips[i] in ["wood", "stone", "metal"]), float(ground.strips[i] in ["grass", "lush", "dry", "blue"]), 0)])
	if not parts.is_empty():
		size = Vector2i(_wide(files[0]) / COARSE)
	var img := Image.create_empty(maxi(size.x, 2), maxi(size.y, 2), false, Image.FORMAT_RGB8)
	img.fill(all)
	for p: Array in parts:
		img.fill_rect(Rect2i(p[0].position / COARSE, p[0].size / COARSE), p[1])
	bytes += img.get_data_size()
	return ImageTexture.create_from_image(img)


## The size the boxes in place.json are measured in, also when a machine with little memory has the pictures half as large.
func _wide(file: String) -> Vector2:
	return Vector2(book.texture(file).get_size()) * book.smaller


static func is_built(p: Dictionary) -> bool:
	return float(p.get("sway", 0.0)) < 0.05 and not p.kind in GROWS and not p.kind in WILD or p.kind == "nets"


func _row(files: Array) -> Image:
	var all: Array[Image] = []
	var size := Vector2i.ZERO
	for file: String in files:
		var img := WldBook._image(book.folder.path_join(file))
		if img == null:
			continue
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		all.append(img)
		size = Vector2i(size.x + img.get_width(), maxi(size.y, img.get_height()))
	if all.is_empty():
		return null
	if all.size() == 1:
		return all[0]
	var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var x := 0
	for img in all:
		out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, 0))
		x += img.get_width()
	return out


func _small(img: Image, colour: bool) -> ImageTexture:
	if img == null:
		img = Image.create_empty(PART * 2, PART * 2, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.62, 0.62, 0.62))
	if colour:
		img.premultiply_alpha()
	else:
		img.convert(Image.FORMAT_L8)
	img.resize(maxi(img.get_width() / PART, 2), maxi(roundi(img.get_height() / float(PART)), 2), Image.INTERPOLATE_TRILINEAR)
	img.generate_mipmaps()
	bytes += img.get_data_size()
	return ImageTexture.create_from_image(img)

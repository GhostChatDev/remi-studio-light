class_name WldBook
extends RefCounted
## place.json and its pictures, read with care: what is missing or wrong becomes a plain sentence in `problems`, never a stop.
## Its pictures come in as Image (their .import files say so), so they can be made half as large before they reach the graphics card.
##   var b := WldBook.open("res://art/meadow", 1)        1: whole, 2: half the size in both ways, for machines with little memory

const WIDEST: int = 4096                 # px, more is not sure to work on every phone
const PARTS: int = 6                     # windows of a layer that can shine

var folder: String = ""
var data: Dictionary = {}
var smaller: int = 1
var problems: Array[String] = []
var bytes: int = 0                       # of all pictures on the graphics card
var _done: Dictionary = {}


static func open(folder_: String, smaller_: int = 1) -> WldBook:
	var b := WldBook.new()
	b.folder = folder_.trim_suffix("/")
	b.smaller = smaller_
	var file := b.folder.path_join("world.json")            # a place of own pictures: place.py writes it beside place.json
	if not FileAccess.file_exists(file):
		file = b.folder.path_join("place.json")
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	if got == null:
		b.problems.append("%s is not there or is no JSON. Paint the place:  python3 tools/pictures/place.py paint %s/place.txt" % [file, b.folder.trim_prefix("res://")])
	elif not got is Dictionary or got.get("format") != 1:
		b.problems.append("%s: this kit reads \"format\": 1" % file)
	else:
		b.data = got
	return b


func num(of: Dictionary, word: String, usual: float) -> float:
	var v: Variant = of.get(word, usual)
	if v is float or v is int:
		return float(v)
	problems.append("place.json: \"%s\" should be a number, %s is used" % [word, usual])
	return usual


func pair(of: Dictionary, word: String, usual: Vector2) -> Vector2:
	var v: Variant = of.get(word)
	return Vector2(v[0], v[1]) if v is Array and v.size() >= 2 and v[0] is float and v[1] is float else usual


func list(word: String) -> Array:
	var v: Variant = data.get(word, [])
	return v if v is Array else []


## The nth thing of its name: place.txt paints large things twice ("willow" and "willow~2") when the level sets them down twice, they take turns.
static func version(known: Dictionary, id: String, nth: int) -> Dictionary:
	return known[id + "~2"] if nth % 2 == 1 and known.has(id + "~2") else known[id]


## A picture as a texture; null and a sentence when it is not there. gray: one byte a px.
func texture(file: String, gray: bool = false) -> ImageTexture:
	if _done.has(file):
		return _done[file]
	var img := _image(folder.path_join(file))
	if img == null:
		if not gray:
			problems.append("the picture %s is missing. Paint the place:  python3 tools/pictures/place.py paint %s" % [folder.path_join(file), folder.trim_prefix("res://")])
		_done[file] = null
		return null
	img.convert(Image.FORMAT_L8 if gray else Image.FORMAT_RGBA8)
	if not gray and img.detect_alpha() != Image.ALPHA_NONE:
		img.fix_alpha_edges()
	for i in smaller - 1:
		img.shrink_x2()
	bytes += img.get_data_size()
	_done[file] = ImageTexture.create_from_image(img)
	return _done[file]


## Several pictures that go on into each other, as one.
func row(files: Array) -> ImageTexture:
	if files.size() == 1:
		return texture(files[0])
	var name_ := ",".join(files)
	if _done.has(name_):
		return _done[name_]
	var all: Array[Image] = []
	var size := Vector2i.ZERO
	for file: String in files:
		var img := _image(folder.path_join(file))
		if img == null:
			problems.append("the picture %s is missing. Paint the place:  python3 tools/pictures/place.py paint %s" % [folder.path_join(file), folder.trim_prefix("res://")])
			continue
		img.convert(Image.FORMAT_RGBA8)
		all.append(img)
		size = Vector2i(size.x + img.get_width(), maxi(size.y, img.get_height()))
	if all.is_empty():
		return null
	var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var x := 0
	for img in all:
		out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, 0))
		x += img.get_width()
	out.fix_alpha_edges()
	for i in smaller - 1:
		out.shrink_x2()
	while out.get_width() > WIDEST:
		out.shrink_x2()
	bytes += out.get_data_size()
	_done[name_] = ImageTexture.create_from_image(out)
	return _done[name_]


## The gray picture beside it that says where the sun falls. An own picture without one is evenly lit.
func light_of(file: String) -> ImageTexture:
	var t := texture(file.get_basename() + "_light." + file.get_extension(), true)
	if t != null:
		return t
	if not _done.has("even"):
		var img := Image.create_empty(4, 4, false, Image.FORMAT_L8)
		img.fill(Color(0.62, 0.62, 0.62))
		_done["even"] = ImageTexture.create_from_image(img)
	return _done["even"]


static func _image(path: String) -> Image:
	if path.begins_with("res://") and ResourceLoader.exists(path):
		var r: Variant = load(path)
		if r is Image:
			return r.duplicate()
		if r is Texture2D:                                   # somebody imported it as a texture: slower, but right
			return r.get_image()
	if FileAccess.file_exists(path):
		return Image.load_from_file(ProjectSettings.globalize_path(path))
	return null

class_name PntFigure
extends RefCounted
## A painted figure as tools/pictures/pnt_make.py wrote it: figure.json (shape, bones, faces) and paint.webp (its paint).
##   var fig := PntFigure.open("res://game/art/kesra")          the same folder is read only once
##   if not fig.is_whole(): print(fig.problems[0])
## fig.bones: names, parent (number or -1), at, tip in the space in which it was built: x its left, y up, z where it looks, length 1 = sole to crown.

const KIND: String = "studio painted figure"
const VERSION: int = 1

static var smaller: int = 0                # 1: all paint half as large in each direction, 2: a quarter; for weak machines. Figures that are open follow with fit(), see PntSkin.weak
static var _open: Dictionary = {}

var folder: String = ""
var name: String = ""
var kind: String = "person"
var tall: float = 1.0
var names: Array[String] = []
var parent: PackedInt32Array = []
var at: PackedVector3Array = []
var tip: PackedVector3Array = []
var id: Dictionary = {}                    # name of a bone -> its number
var loose: Array = []                      # chains that swing
var plates: Array = []                     # bones of plates that fly off
var shapes: Array = []                     # names of the face shapes
var marks: Dictionary = {}
var face: ArrayMesh = null
var body: ArrayMesh = null
var paint: Texture2D = null
var problems: Array[String] = []
var _ends: Vector2 = Vector2.ZERO
var _stamp: Array = []
var _small: int = 0                        # how much smaller its paint is now
var _paint_file: String = ""


static func open(path: String) -> PntFigure:
	if _open.has(path) and _open[path].is_whole():
		_open[path].fit()
		return _open[path]
	var f := PntFigure.new()
	f.folder = path
	f._read()
	_open[path] = f
	return f


## Its paint in the size that is asked for now. True: it is another one, who shows it has to take it anew.
func fit() -> bool:
	if _small == smaller:
		return false
	_paint(_paint_file)
	return true


static func forget() -> void:
	_open.clear()


func is_whole() -> bool:
	return problems.is_empty()


## How far the weapon goes from the hand that holds it: x behind it (below 0), y before it. Body heights.
func weapon_ends() -> Vector2:
	if _ends == Vector2.ZERO and marks.has("ends"):
		_ends = Vector2(marks.ends[0], marks.ends[1])
	elif _ends == Vector2.ZERO:                 # made with older tools: measured here
		var w: int = id.weapon
		_ends = Vector2(-0.05, 0.1)
		var a := body.surface_get_arrays(0)
		var where: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
		for i in where.size():
			if bones[i * 4] == w:
				_ends.x = minf(_ends.x, where[i].y - at[w].y)
				_ends.y = maxf(_ends.y, where[i].y - at[w].y)
	return _ends


## Every third point of it and the bone that carries it most: enough for a black outline (PntCheck). -> [places, bones, places in the paint, how each looks]
func stamp() -> Array:
	if _stamp.is_empty():
		var where := PackedVector3Array()
		var on := PackedInt32Array()
		var uv := PackedVector2Array()
		var out := PackedVector3Array()
		for m: ArrayMesh in [face, body]:
			if m == null:
				continue
			var a := m.surface_get_arrays(0)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var much: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			for i in range(0, v.size(), 3):
				var best := i * 4
				for k in range(1, 4):
					best = i * 4 + k if much[i * 4 + k] > much[best] else best
				uv.append((a[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
				out.append((a[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i])
				where.append(v[i])
				on.append(bones[best])
		_stamp = [where, on, uv, out]
	return _stamp


## Bytes of its paint in the memory of the graphics card, with the smaller copies.
func bytes() -> int:
	return paint.get_image().get_data_size() if paint != null else 0


func _read() -> void:
	var file := folder.path_join("figure.json")
	if not FileAccess.file_exists(file):
		problems.append("%s is not there: make the figure with tools/pictures/pnt_make.py" % file)
		return
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not j is Dictionary or j.get("kind", "") != KIND:
		problems.append("%s is no painted figure: its \"kind\" must be \"%s\"" % [file, KIND])
		return
	if int(j.get("version", 0)) != VERSION:
		problems.append("%s has version %s, this kit reads version %d: make the figure again with the tools of this studio" % [file, j.get("version"), VERSION])
		return
	name = j.name
	kind = j["is"]
	tall = j.get("tall", 1.0)
	loose = j.loose
	plates = j.plates
	shapes = j.shapes
	marks = j.marks
	for b: Dictionary in j.bones:
		id[b.name] = names.size()
		names.append(b.name)
		at.append(_v(b.at))
		tip.append(_v(b.tip))
	for b: Dictionary in j.bones:
		parent.append(id.get(b.parent, -1))
	for part: String in j.parts:
		var m := _mesh(j.parts[part])
		if part == "face":
			face = m
		else:
			body = m
	_paint(folder.path_join(j.paint))


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## Bytes, small numbers made large again. Bytes and half numbers go through a picture: that way the engine does the work, not a loop.
static func _raw(d: Dictionary) -> PackedByteArray:
	var n := int(d.n)
	var kind: String = d["as"]
	var got := Marshalls.base64_to_raw(d.data).decompress(n * (1 if kind == "b" else (2 if kind == "h" else 4)), FileAccess.COMPRESSION_DEFLATE)
	if kind == "b":
		var img := Image.create_from_data(256, n / 1024, false, Image.FORMAT_RGBA8, got)
		img.convert(Image.FORMAT_RGBAF)
		return img.get_data()
	if kind == "h":
		var img := Image.create_from_data(256, n / 768, false, Image.FORMAT_RGBH, got)
		img.convert(Image.FORMAT_RGBF)
		return img.get_data()
	return got


func _mesh(d: Dictionary) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var n := int(d.points)
	arrays[Mesh.ARRAY_VERTEX] = _raw(d.pos).to_vector3_array()
	arrays[Mesh.ARRAY_NORMAL] = _raw(d.normal).to_vector3_array().slice(0, n)
	arrays[Mesh.ARRAY_TEX_UV] = _raw(d.uv).to_vector2_array()
	arrays[Mesh.ARRAY_BONES] = _raw(d.bones).to_int32_array()
	arrays[Mesh.ARRAY_WEIGHTS] = _raw(d.weights).to_float32_array().slice(0, n * 4)
	arrays[Mesh.ARRAY_INDEX] = _raw(d.tri).to_int32_array()
	arrays[Mesh.ARRAY_COLOR] = _raw(d.colour).to_color_array().slice(0, n)
	arrays[Mesh.ARRAY_TEX_UV2] = _under(arrays[Mesh.ARRAY_BONES], arrays[Mesh.ARRAY_WEIGHTS], n)
	var m := ArrayMesh.new()
	var moves := []
	if d.has("shapes"):
		m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED      # whole faces, not differences: a difference of 0 between two normals can't be kept in a mesh, and the light on her face would turn
		var rest_: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for s: String in d.shapes:
			m.add_blend_shape(s)
			var one := []
			one.resize(Mesh.ARRAY_MAX)
			var there := _raw(d.shapes[s]).to_vector3_array()
			for i in n:
				there[i] += rest_[i]
			one[Mesh.ARRAY_VERTEX] = there
			one[Mesh.ARRAY_NORMAL] = arrays[Mesh.ARRAY_NORMAL]
			moves.append(one)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, moves)
	return m


## How much each point belongs to a leg, 0 to 1: x of UV2. How much to something that hangs: y; -1: wood that is carried.
func _under(bones: PackedInt32Array, weights: PackedFloat32Array, n: int) -> PackedVector2Array:
	var got := PackedVector2Array()
	got.resize(n)
	var share := PackedFloat32Array()
	share.resize(names.size())
	if kind == "person":
		for one: String in ["thigh_r", "thigh_l", "shin_r", "shin_l", "foot_r", "foot_l", "toes_r", "toes_l"]:
			if id.has(one):
				share[id[one]] = 1.0
	var hangs := PackedFloat32Array()
	hangs.resize(names.size())
	for chain: Dictionary in loose:
		for one: String in chain.bones:
			if chain.kind != "ribbon":               # a ribbon hangs on the weapon, that may reach over an edge
				hangs[id[one]] = 1.0
	if id.has("weapon") and marks.get("holds", "") in ["oar", "pencil"]:      # old wood: its shade stays brown
		hangs[id.weapon] = -1.0
		for one: String in ["bend0", "bend1", "bend2"]: if id.has(one): hangs[id[one]] = -1.0          # a pencil that bends (frog)
	for i in n * 4:
		got[i >> 2] += Vector2(share[bones[i]], hangs[bones[i]]) * weights[i]
	return got


func _paint(file: String) -> void:
	_paint_file = file
	_small = smaller
	var img: Image = null
	if ResourceLoader.exists(file):
		var t := load(file) as Texture2D
		img = t.get_image() if t != null else null
	if img == null and FileAccess.file_exists(file):         # made a moment ago, not imported yet
		img = Image.load_from_file(file)
	if img == null:
		problems.append("%s is not there" % file)
		return
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for i in smaller:
		img.resize(maxi(img.get_width() / 2, 64), maxi(img.get_height() / 2, 64), Image.INTERPOLATE_BILINEAR)
	img.generate_mipmaps()
	paint = ImageTexture.create_from_image(img)

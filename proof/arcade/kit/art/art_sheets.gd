class_name ArtSheets
extends Node2D
## The two sheets of an art. The page: its bare margin, torn or straight, lies on the land and under the people, so nobody who comes in from the side is hidden by it.
## The sheet: the whole picture once more, over everything of the world, only for what the paper itself does (its tooth, a darker corner).
##   var s := ArtSheets.new();  s.lay(craft, words)            s.follow(corner, beat, place)

const Z: int = 44                             # the sheet: over everything of the world (WldPlace.Z), under numbers and menus
const PAGE: int = -5                          # the page: over the ground and the shadows on it, under everybody who walks there
const EDGE: float = 170.0                     # px outside of the picture, for a camera that shakes
const DEEP: float = 210.0                     # px from the edge in which there can be a margin

var page: Node2D = null
var _paper: ShaderMaterial


func _init() -> void:
	z_as_relative = false


static func with_craft(file: String, craft: String) -> Shader:
	var s := Shader.new()
	s.code = (load("res://kit/art/%s.gdshader" % file) as Shader).code.replace("res://kit/art/crafts/ink.gdshaderinc", craft)
	return s


func lay(craft: String, words: Dictionary) -> void:
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	copy.z_as_relative = false
	copy.z_index = Z
	add_child(copy)
	_paper = ShaderMaterial.new()
	_paper.shader = with_craft("art_sheet", craft)
	var sheet := Polygon2D.new()
	var far := WldPlace.VIEW + Vector2(EDGE, EDGE)
	sheet.polygon = PackedVector2Array([Vector2(-EDGE, -EDGE), Vector2(far.x, -EDGE), far, Vector2(-EDGE, far.y)])
	sheet.material = _paper
	sheet.z_as_relative = false
	sheet.z_index = Z
	add_child(sheet)
	var all: Array[ShaderMaterial] = [_paper]
	if float(words.get("art_frame", 0.0)) > 0.0:
		page = Node2D.new()
		page.z_as_relative = false
		page.z_index = PAGE
		var m := ShaderMaterial.new()
		m.shader = with_craft("art_page", craft)
		page.material = m
		page.draw.connect(_draw_page)
		add_child(page)
		all.append(m)
	for m in all:
		for one: String in words:
			m.set_shader_parameter(one, words[one])


## Only a ring, not the whole picture: in the middle there is never a margin.
func _draw_page() -> void:
	var v := WldPlace.VIEW
	for r: Rect2 in [Rect2(-EDGE, -EDGE, v.x + EDGE * 2.0, EDGE + DEEP), Rect2(-EDGE, v.y - DEEP, v.x + EDGE * 2.0, EDGE + DEEP), Rect2(-EDGE, DEEP, EDGE + DEEP, v.y - DEEP * 2.0), Rect2(v.x - DEEP, DEEP, EDGE + DEEP, v.y - DEEP * 2.0)]:
		page.draw_rect(r, Color.WHITE)


func follow(corner: Vector2, beat: float, place: WldPlace) -> void:
	position = corner
	_paper.set_shader_parameter("corner", corner)
	_paper.set_shader_parameter("art_beat", beat)
	if place != null:
		for w: String in ["key", "shade", "haze", "sky", "low", "glow"]:
			var v: Color = place.now[w]
			_paper.set_shader_parameter("hour_" + w, Vector3(v.r, v.g, v.b))
			if page != null and w == "key":
				page.material.set_shader_parameter("art_key_now", Vector3(v.r, v.g, v.b))
		_paper.set_shader_parameter("hour_moon", float(place.now.moon))

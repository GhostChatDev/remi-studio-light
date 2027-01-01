class_name GameToon
extends RefCounted
## Dresses models in the look of this game: flat tones, one thin line, white touches. The colour is that of the model's own material.
##   GameToon.dress(node)            everything below it; paint: other colours by the name of the material

const TOON: Shader = preload("res://game/toon.gdshader")
const LINE: Shader = preload("res://game/line.gdshader")
const MANY: Shader = preload("res://game/many.gdshader")
const MANY_LINE: Shader = preload("res://game/many_line.gdshader")
const PAINTED: Shader = preload("res://game/painted.gdshader")
const MOST: int = 32                   # pieces of one body
const EYES: Array[String] = ["white", "iris_dark", "iris", "iris_light", "pupil", "glint", "lash", "brow", "mouth"]
const SKIN: Array[String] = ["skin", "face"]

static var _made: Dictionary = {}      # one material for all that look the same
static var _joined: Dictionary = {}    # the bodies made of many pieces: [mesh, pieces]


## All pieces that hang on the same bones become one: a phone draws a body once then, and not once for each of its 25 materials (and as often again for line and
## shadow). Which piece a corner belongs to stands in its colour, the colours of the pieces in a table (many.gdshader). Dressed again it only gets another table.
static func dress(node: Node, line: bool = true, paint: Dictionary = {}) -> void:
	var groups := {}
	for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		if m.has_meta("pieces"):
			m.material_override = _table(m.get_meta("pieces"), line, paint)
		elif _is_painted(m):
			m.material_override = _painted(m, line)
		elif m.mesh != null and not m.is_queued_for_deletion():
			(groups.get_or_add([m.get_parent(), m.skeleton, m.skin], []) as Array).append(m)
	for key: Array in groups:
		_join(groups[key], line, paint)


## A body with a picture for a skin keeps it: its strokes are the look, not a table of colours.
static func _is_painted(m: MeshInstance3D) -> bool:
	var was := m.mesh.surface_get_material(0) as BaseMaterial3D if m.mesh != null and m.mesh.get_surface_count() == 1 else null
	return was != null and was.albedo_texture != null


static func _painted(m: MeshInstance3D, line: bool) -> Material:
	var skin: Texture2D = (m.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture
	var key := "painted %d %s" % [skin.get_instance_id(), line]
	if not _made.has(key):
		var out := ShaderMaterial.new()
		out.shader = PAINTED
		out.set_shader_parameter("skin", skin)
		if line:
			out.next_pass = ShaderMaterial.new()
			(out.next_pass as ShaderMaterial).shader = LINE
			(out.next_pass as ShaderMaterial).set_shader_parameter("px", 2.2)
		_made[key] = out
	return _made[key]


## Brush strokes over the finished 3D picture and under the words (GameData.STROKES).
static func strokes() -> CanvasLayer:
	var coat := CanvasLayer.new()
	coat.layer = 0
	var glass := ColorRect.new()
	glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brush := ShaderMaterial.new()
	brush.shader = load("res://game/strokes.gdshader")
	glass.material = brush
	coat.add_child(glass)
	return coat


## A file that does not say which way its faces look: each corner looks where its triangles do.
static func _ways(at: PackedVector3Array, order: Variant) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(at.size())
	var ends: PackedInt32Array = order if order != null else PackedInt32Array(range(at.size()))
	for k in range(0, ends.size() - 2, 3):
		var a := at[ends[k]]
		var way := (at[ends[k + 2]] - a).cross(at[ends[k + 1]] - a)      # Godot winds its faces clockwise
		for c in 3:
			out[ends[k + c]] += way
	for k in out.size():
		out[k] = out[k].normalized() if out[k].length_squared() > 0.0 else Vector3.UP
	return out


static func _join(all: Array, line: bool, paint: Dictionary) -> void:
	var first: MeshInstance3D = all[0]
	var key := "+".join(all.map(func(m: MeshInstance3D) -> String: return str(m.mesh.get_instance_id())))
	if not _joined.has(key):
		var pieces: Array[Array] = []            # [name, colour]
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		var points := PackedVector3Array()
		var ways := PackedVector3Array()
		var who := PackedColorArray()
		var bones := PackedInt32Array()
		var pulls := PackedFloat32Array()
		var order := PackedInt32Array()
		for m: MeshInstance3D in all:
			for i in m.mesh.get_surface_count():
				var was := m.mesh.surface_get_material(i)
				var a := m.mesh.surface_get_arrays(i)
				var from := points.size()
				var painted: bool = a[Mesh.ARRAY_COLOR] != null and (was == null or was is BaseMaterial3D and was.vertex_color_use_as_albedo)
				var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var up: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else _ways(at, a[Mesh.ARRAY_INDEX])
				if m.skin == null:                   # what no bone carries keeps its place
					at = m.transform * at
					var turn := Transform3D(m.transform.basis.inverse().transposed(), Vector3.ZERO)
					up = turn * up
				points.append_array(at)
				ways.append_array(up)
				var mark := PackedColorArray()
				mark.resize(at.size())
				mark.fill(Color8(pieces.size(), 0, 0))
				if painted:                          # its colours stand on the corners: each becomes a piece
					mark = _corners(a[Mesh.ARRAY_COLOR], was, pieces, MOST - mini(all.size() - 1, 16))
				who.append_array(mark)
				if a[Mesh.ARRAY_BONES] != null:
					bones.append_array(a[Mesh.ARRAY_BONES])
					pulls.append_array(a[Mesh.ARRAY_WEIGHTS])
				var ends: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(at.size()))
				for k in ends.size():
					ends[k] += from
				order.append_array(ends)
				if painted:
					continue
				if pieces.size() >= MOST:            # more materials than the table has room for: the nearest colour serves
					var c: Color = (was as BaseMaterial3D).albedo_color if was is BaseMaterial3D else Color.WHITE
					var near := Color8(_nearest(pieces, c), 0, 0)
					for k in at.size():
						who[from + k] = near
					continue
				pieces.append([was.resource_name if was != null else "", (was as BaseMaterial3D).albedo_color if was is BaseMaterial3D else Color.WHITE])
		assert(pieces.size() <= MOST, "many.gdshader has room for %d pieces" % MOST)
		out[Mesh.ARRAY_VERTEX] = points
		out[Mesh.ARRAY_NORMAL] = ways
		out[Mesh.ARRAY_COLOR] = who
		out[Mesh.ARRAY_INDEX] = order
		if bones.size() > 0:
			out[Mesh.ARRAY_BONES] = bones
			out[Mesh.ARRAY_WEIGHTS] = pulls
		var one := ArrayMesh.new()
		one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if bones.size() == points.size() * 8 else 0)
		one.custom_aabb = first.mesh.get_aabb() if all.size() == 1 else all.reduce(func(box: AABB, m: MeshInstance3D) -> AABB: return box.merge(m.transform * m.mesh.get_aabb() if m.skin == null else m.mesh.get_aabb()), first.transform * first.mesh.get_aabb() if first.skin == null else first.mesh.get_aabb())
		_joined[key] = [one, pieces]
	var shown := MeshInstance3D.new()
	shown.name = "body"
	shown.mesh = _joined[key][0]
	shown.skin = first.skin
	shown.set_meta("pieces", _joined[key][1])
	shown.material_override = _table(_joined[key][1], line, paint)
	first.get_parent().add_child(shown)
	shown.skeleton = first.skeleton
	for m: MeshInstance3D in all:
		m.mesh = null
		m.queue_free()


## Colours of corners as pieces: [index in the red of each corner]. When there are too many, those that are nearly the same become one.
static func _corners(colours: PackedColorArray, was: Material, pieces: Array[Array], most: int) -> PackedColorArray:
	var tint: Color = (was as BaseMaterial3D).albedo_color if was is BaseMaterial3D else Color.WHITE
	var out := PackedColorArray()
	out.resize(colours.size())
	for fine: int in [32, 16, 8, 5, 3]:
		var known := {}
		for c in colours:
			var key := Vector3i((Vector3(c.r, c.g, c.b) * fine).round())
			if not known.has(key):
				known[key] = c
		if known.size() > most - pieces.size() and fine > 3:
			continue
		var place := {}
		for key: Vector3i in known:
			var c: Color = (known[key] as Color).linear_to_srgb() * tint      # a GLB keeps them linear
			c.a = 1.0
			if pieces.size() >= MOST:
				place[key] = _nearest(pieces, c)
			else:
				place[key] = pieces.size()
				pieces.append(["corner", c])
		for i in colours.size():
			out[i] = Color8(place[Vector3i((Vector3(colours[i].r, colours[i].g, colours[i].b) * fine).round())], 0, 0)
		break
	return out


static func _nearest(pieces: Array[Array], c: Color) -> int:
	var best := 0
	for i in pieces.size():
		var p: Color = pieces[i][1]
		var b: Color = pieces[best][1]
		if Vector3(p.r - c.r, p.g - c.g, p.b - c.b).length() < Vector3(b.r - c.r, b.g - c.g, b.b - c.b).length():
			best = i
	return best


## The table of colours. rule: x white touches, y as round as a face, z 1 is flat: no light, no line.
static func _table(pieces: Array, line: bool, paint: Dictionary) -> Material:
	var key := "many %s %s" % [pieces.map(func(p: Array) -> String: return "%s %s" % [p[0], (paint.get(p[0], p[1]) as Color).to_html()]), line]
	if _made.has(key):
		return _made[key]
	var base := PackedVector3Array()
	var shade := PackedVector3Array()
	var lift := PackedVector3Array()
	var rule := PackedVector3Array()
	var own := PackedColorArray()
	for p: Array in pieces:
		var what: String = p[0]
		var colour: Color = paint.get(what, p[1])
		base.append(_plain(colour))
		own.append(colour)
		shade.append(_plain(darker(colour)))
		lift.append(_plain(colour.lerp(Color.WHITE, 0.45)))
		rule.append(Vector3(0.0 if what in SKIN or not line else 1.0, 0.85 if what == "face" else 0.0, 1.0 if what in EYES or "glow" in what else 0.0))
	base.resize(MOST)
	shade.resize(MOST)
	lift.resize(MOST)
	rule.resize(MOST)
	own.resize(MOST)
	var out := ShaderMaterial.new()
	out.shader = MANY
	out.set_shader_parameter("bases", base)
	out.set_shader_parameter("flats", own)
	out.set_shader_parameter("shades", shade)
	out.set_shader_parameter("lifts", lift)
	out.set_shader_parameter("rules", rule)
	if line:
		var hull := ShaderMaterial.new()
		hull.shader = MANY_LINE
		hull.set_shader_parameter("rules", rule)
		out.next_pass = hull
	_made[key] = out
	return out


static func of(colour: Color, what: String = "", line: bool = true) -> Material:
	var key := "%s %s %s" % [colour.to_html(), what if what in EYES or what in SKIN or "glow" in what else "", line]
	if _made.has(key):
		return _made[key]
	var out: Material
	if what in EYES or "glow" in what:
		var flat := StandardMaterial3D.new()
		flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flat.albedo_color = colour
		out = flat
	else:
		var toon := ShaderMaterial.new()
		toon.shader = TOON
		toon.set_shader_parameter("base", _plain(colour))
		toon.set_shader_parameter("shade", _plain(darker(colour)))
		toon.set_shader_parameter("lift", _plain(colour.lerp(Color.WHITE, 0.45)))
		toon.set_shader_parameter("white", 0.0 if what in SKIN or not line else 1.0)
		toon.set_shader_parameter("round_face", 0.85 if what == "face" else 0.0)
		if line:
			var hull := ShaderMaterial.new()
			hull.shader = LINE
			toon.next_pass = hull
		out = toon
	_made[key] = out
	return out


## Shade is not only darker: it goes a little to blue and is richer.
static func darker(c: Color) -> Color:
	var away := wrapf(0.72 - c.h, -0.5, 0.5)
	return Color.from_hsv(fposmod(c.h + clampf(away, -0.03, 0.03), 1.0), minf(c.s * 1.1, 1.0), c.v * 0.68)


static func _plain(c: Color) -> Vector3:
	var l := c.srgb_to_linear()
	return Vector3(l.r, l.g, l.b)

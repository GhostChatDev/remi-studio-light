extends TestKit
## The usual shaders and the crafts fit together: every place where a craft is put in is there exactly once, and every craft knows every function.

const FOLDERS: Dictionary = {"wld": "res://kit/world/", "pnt": "res://kit/paint/", "art": "res://kit/art/"}


func run() -> void:
	ArtBrush.forget()
	var ink := ArtBook.open(ArtLook.file_of("ink")).craft_file()
	var many := 0
	for kind: String in ArtBrush.PLACES:
		var path: String = FOLDERS[kind.left(3)] + kind + ".gdshader"
		if not ResourceLoader.exists(path):
			print("NOT CHECKED: %s is not in this copy of the kits" % kind)
			continue
		many += 1
		var usual: Shader = load(path)
		var before := usual.code
		var code := ArtBrush.code_of(ink, kind, usual.code)
		check(code != "" and code != before and usual.code == before, "%s: the craft goes in, the usual shader stays" % kind)
		check(code.count("#include \"%s\"" % ink) == 1, "%s: the craft is in it once" % kind)
		check(code.count("{") == code.count("}"), "%s: no bracket is lost" % kind)
		var broken: Array[String] = []
		for word in ArtBook.CRAFTS:
			var own := ArtBrush.made("res://kit/art/crafts/%s.gdshaderinc" % word, usual)
			if own == null or not own.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return u.name == "art_paper"):
				broken.append(word)
		check(broken.is_empty(), "%s: the engine takes the shader of every craft %s" % [kind, broken])
	check(many >= 13, "%d kinds of things" % many)
	check(ArtBrush.told.is_empty(), "nothing to tell %s" % [ArtBrush.told])
	check(ArtBrush.kind_of(null) == "" and ArtBrush.kind_of(Shader.new()) == "", "a shader that no art knows is left alone")
	check(ArtBrush.code_of(ink, "wld_layer", "void fragment() { }") == "" and ArtBrush.told.size() == 1, "a shader that has changed too much keeps its usual look, and that is told")
	ArtBrush.forget()
	_crafts()
	_banks()


## What art_base.gdshaderinc promises: every function of the list stands in every craft, inside its own section.
func _crafts() -> void:
	var base := FileAccess.get_file_as_string("res://kit/art/art_base.gdshaderinc")
	var wanted := {}
	var find := RegEx.create_from_string("(?:vec4|vec3|float) (art_[a-z_]+)\\(")
	var section := ""
	for line in base.split("\n"):
		if not line.begins_with("//"):
			break
		if line.begins_with("//   ART_"):
			section = line.trim_prefix("//   ").get_slice(" ", 0)
		for m in find.search_all(line):
			wanted[m.get_string(1)] = section
	check(wanted.size() == 20, "%d functions in the list" % wanted.size())
	for word in ArtBook.CRAFTS:
		var text := FileAccess.get_file_as_string("res://kit/art/crafts/%s.gdshaderinc" % word)
		check(text.split("\n").size() <= 400, "%s: not longer than 400 lines" % word)
		var missing: Array[String] = []
		for f: String in wanted:
			var at := text.find(" %s(" % f)
			var from := text.rfind("#ifdef ", at)
			if at < 0 or text.substr(from + 7).get_slice("\n", 0).strip_edges() != wanted[f]:
				missing.append(f)
		check(missing.is_empty(), "%s knows every function, each in its section %s" % [word, missing])


## A pool ends at the painted face of its bank: under a deck before the cut that the place gives, at an open bank behind it.
func _banks() -> void:
	var g := WldGround.new()
	g.line.resize(1001)
	g.line.fill(900)
	for x in 1001:
		if x < 200 or x >= 800:
			g.line[x] = 400
	var open := ArtBrush.insets(g, PackedVector2Array([Vector2(200 - 30, 1.0), Vector2(800 + 30, -1.0)]))
	check(open.size() == 8 and open[0] > 0.0 and open[1] > 0.0 and open[0] <= 30.0 and open[1] <= 30.0, "open bank: not farther than the water laps %s" % [open])
	var level := PackedInt32Array()
	level.resize(601)
	level.fill(400)
	g.boards = [{"from": 200.0, "to": 800.0, "line": level, "wears": "wood"}]
	var decked := ArtBrush.insets(g, PackedVector2Array([Vector2(WldMaker.bank_end(g, 200, 1.0), 1.0), Vector2(WldMaker.bank_end(g, 800, -1.0), -1.0)]))
	check(decked[0] < 0.0 and decked[1] < 0.0, "under a deck the water goes on to the earth, no bare strip between them %s" % [decked])
	g.free()

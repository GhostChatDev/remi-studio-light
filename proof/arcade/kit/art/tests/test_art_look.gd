extends TestKit
## An art goes on, changes and goes off while the game is played; off, everything is as it was.

const PLACE: String = "res://kit/world/places/meadow"
const MOST_MB: float = 12.0

var world: Node2D
var place: WldPlace


func run() -> void:
	ActInput.setup()
	world = Node2D.new()
	root.add_child(world)
	place = WldPlace.open(world, PLACE, {"hour": 12.0})
	await frames(2)
	var before := _state()
	check(before.size() > 8, "%d materials in the place" % before.size())
	await _on_and_off(before)
	await _people()
	_kinds()
	_lent()
	_signs_and_page()
	_words()
	await _own()
	_bits()
	world.free()
	ArtSoft.forget()
	ArtBrush.forget()


## Every material of the place: its shader and all that it has been told.
func _state() -> Dictionary:
	var out := {}
	for m: ShaderMaterial in place.flock:
		var said := {}
		for u in m.shader.get_shader_uniform_list():
			said[u.name] = m.get_shader_parameter(u.name)
		out[m] = [m.shader, said]
	return out


func _same(a: Dictionary, b: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for m: ShaderMaterial in a:
		if a[m][0] != b[m][0]:
			out.append("another shader")
		for word: String in a[m][1]:
			if not word in ["clock", "gust"] and a[m][1][word] != b[m][1].get(word):
				out.append(word)
	return out


func _on_and_off(before: Dictionary) -> void:
	paused = true                                                                 # the hour and the wind stand still
	var rows := place.hours.rows
	var veil := place.veil
	for word: String in ArtLook.names():
		var look := ArtLook.put(world, word)
		check(look != null and look.word == word and ArtLook.now(world) == look, "%s is on" % word)
		check(look.told.is_empty(), "%s: nothing to tell %s" % [word, look.told])
		var old := before.keys().filter(func(m: ShaderMaterial) -> bool: return m.shader == before[m][0] and ArtBrush.kind_of(m.shader) != "")
		check(old.is_empty(), "%s: nothing in the place keeps its usual shader (%d)" % [word, old.size()])
		check(look.bytes() / 1048576.0 <= MOST_MB, "%s: %.1f MB of pictures more, %d at most" % [word, look.bytes() / 1048576.0, int(MOST_MB)])
		check(look.find_children("*", "BackBufferCopy", true, false).size() == 1, "%s: the whole picture is gone over once" % word)
	check(world.get_children(true).filter(func(n: Node) -> bool: return n is ArtLook).size() == 1, "one art at a time")
	ArtLook.put(world, "")
	await process_frame
	check(ArtLook.now(world) == null, "off")
	check(place.hours.rows == rows and place.veil == veil, "the day and the veil are the usual ones again")
	var wrong := _same(before, _state())
	check(wrong.is_empty(), "every material is as it was %s" % [wrong])
	check(place.flock.all(func(m: ShaderMaterial) -> bool: return m.get_shader_parameter("art_wash") == null), "and nothing of the art stays in it")
	paused = false


func _people() -> void:
	ArtLook.put(world, "paper")
	var hero := ActHero.new()
	hero.size = Vector2i(84, 240)
	world.add_child(hero)
	hero.place(Vector2(600, place.ground.stands(600, -100000)))
	var skin := PntSkin.wear(hero, "res://kit/paint/cast/kesra")
	var show: ShaderMaterial = skin.body.paper.material
	await frames(2)
	check("ART_SHOW" in show.shader.code, "who comes later is painted too")
	var drawn := 0
	for i in 60:
		await physics_frame
		drawn += 1 if skin.body.view.render_target_update_mode == SubViewport.UPDATE_ONCE else 0
	near(drawn, 12, 2, "card is drawn twelve times a second")
	var at := hero.position
	ArtLook.put(world, "")
	check(skin.body.view.render_target_update_mode == SubViewport.UPDATE_WHEN_PARENT_VISIBLE and ArtBrush.kind_of(show.shader) == "pnt_show", "off: drawn in every step again, with his usual shader")
	check(hero.position == at, "and he stands where he stood")
	hero.free()


## What is built by hands and what is a tangle: the arts draw them in another way.
func _kinds() -> void:
	check(ArtSoft.is_built({"kind": "tower", "sway": 0.0}) and ArtSoft.is_built({"kind": "nets", "sway": 0.3}), "a tower is built, and so are nets that hang in the wind")
	check(not ArtSoft.is_built({"kind": "tree", "sway": 0.4}) and not ArtSoft.is_built({"kind": ArtSoft.GROWS[0]}), "a tree and %s are not" % ArtSoft.GROWS[0])
	ArtLook.put(world, "ink")
	var seen := {"built": 0, "tangled": 0}
	for m: ShaderMaterial in place.flock:
		var map: Texture2D = m.get_shader_parameter("art_kinds")
		if map == null:
			continue
		var img := map.get_image()
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				seen.built += int(img.get_pixel(x, y).r > 0.5)
				seen.tangled += int(img.get_pixel(x, y).g > 0.5)
	check(seen.built > 100 and seen.tangled > 100, "the shaders are told of both: %s" % seen)


## Birds, butterflies and ropes have no material of their own: an art lends them one and takes it back.
func _lent() -> void:
	ArtLook.put(world, "")
	var bare := place.find_children("*", "", true, false).filter(func(n: Node) -> bool: return ArtBrush.bare(n))
	ArtLook.put(world, "chalk")
	check(not bare.is_empty() and bare.all(func(n: CanvasItem) -> bool: return "art_paper" in (ClassDB.class_get_property(n, "material") as ShaderMaterial).shader.code or "ART_SMALL" in (ClassDB.class_get_property(n, "material") as ShaderMaterial).shader.code), "%d things that are drawn without a material are painted too" % bare.size())
	ArtLook.put(world, "")
	check(bare.all(func(n: CanvasItem) -> bool: return ClassDB.class_get_property(n, "material") == null), "and are left without one when the art goes")


## Warnings and numbers are painted in every art, and the margin of the page lies under the people.
func _signs_and_page() -> void:
	ArtLook.put(world, "")
	check(ArtLook.signs_in(world) == null, "the usual look has no painted signs here")
	var look := ArtLook.put(world, "ink")
	check(ArtLook.signs_in(world) != null, "an art brings them along")
	var pages := look.find_children("*", "Node2D", true, false).filter(func(n: Node2D) -> bool: return n.z_index == ArtSheets.PAGE)
	check(look.number("frame") > 0.0 and pages.size() == 1 and ArtSheets.PAGE < 0, "the page lies under the people, who stand at 0")
	ArtLook.put(world, "")
	check(ArtLook.signs_in(world) == null, "and takes them away again")
	var own: Node = load(ArtLook.SIGNS).call("over", place, {"counter": false})
	ArtLook.put(world, "water")
	check(ArtLook.signs_in(world) == own, "a game that has its own keeps them")
	ArtLook.put(world, "")
	check(is_instance_valid(own) and ArtLook.signs_in(world) == own, "also when the art goes")
	own.free()


func _words() -> void:
	check(ArtLook.put(world, "ink") != null, "ink")
	var look := ArtLook.put(world, "nothing_of_that_name")
	check(look != null and look.word == "ink", "a word that there is not changes nothing")
	check(look.colour("letters") == look.book.colours.letters, "a menu can ask for the colour of its letters")
	var was := place.hour
	place.hour = 22.0
	check(place.now.sky.is_equal_approx(look.book.hours.night.sky) or place.now.sky != WldHours.open().at(22.0).sky, "the night has the colours of the art")
	place.hour = was
	ProjectSettings.set_setting(ArtLook.SETTING, "block")
	check(ArtLook.wear(world).word == "block", "the word of the project setting")
	ProjectSettings.set_setting(ArtLook.SETTING, "")
	check(ArtLook.wear(world) == null, "no word: the usual look")
	DirAccess.make_dir_recursive_absolute("user://art_test")
	_write("user://art_test/place.txt", "name: X\nart: water     # wet\n")
	check(ArtLook.said_in("user://art_test") == "water", "the word in place.txt")
	var other := Node2D.new()                                 # a place that is opened puts the craft on by itself
	root.add_child(other)
	var folder := "res://kit/world/places/meadow"
	ProjectSettings.set_setting(ArtLook.SETTING, "ink")
	var first := WldPlace.open(other, folder)
	check(ArtLook.now(other) != null and ArtLook.now(other).word == "ink", "open() wears the word of the project")
	ProjectSettings.set_setting(ArtLook.SETTING, "")
	ArtLook.put(other, "chalk")
	first.free()
	WldPlace.open(other, folder)
	check(ArtLook.now(other) != null and ArtLook.now(other).word == "chalk", "a craft put on by hand stays on in the next place")
	other.free()


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## The eighth art is a copy of a text with another colour in it.
func _own() -> void:
	var text := FileAccess.get_file_as_string(ArtLook.file_of("ink")).replace("paper: f7ecd4", "paper: d0e8d0")
	_write("user://art_test/mine.txt", text)
	var look := ArtLook.put(world, "user://art_test/mine.txt")
	check(look != null and look.colour("paper") == Color("d0e8d0"), "a copied text is an art of its own")
	var m: ShaderMaterial = place.flock.filter(func(x: ShaderMaterial) -> bool: return x.get_shader_parameter("art_paper") != null)[0]
	var to: Vector3 = m.get_shader_parameter("art_paper")
	near(to.y, Color("d0e8d0").g, 0.01, "and its colour reaches the shader")
	await frames(3)
	ArtLook.put(world, "")
	for file: String in ["place.txt", "mine.txt"]:
		DirAccess.remove_absolute("user://art_test/" + file)
	DirAccess.remove_absolute("user://art_test")


## Sparks and dust are painted by the art, and by whoever painted them before when it is off.
func _bits() -> void:
	var j := ActJuice.new()
	world.add_child(j)
	var heard := []
	var had := func(what: String, _at: Vector2, _w: int, _d: Vector2) -> void: heard.append(what)
	j.painter = had
	var look := ArtLook.put(world, "chalk")
	look.bits._physics_process(0.0)
	ActJuice.hit(Vector2(100, 100), 2)
	ActJuice.dust(Vector2(100, 100), 1.0)
	check(heard.is_empty() and look.bits.bits.size() > 8, "the art draws them: %d bits" % look.bits.bits.size())
	for i in 40:
		look.bits.step()
	check(look.bits.bits.is_empty(), "and they go")
	for i in 40:
		ActJuice.hit(Vector2(100, 100), 4)
	check(look.bits.bits.size() <= ArtBits.MOST, "never more than %d" % ArtBits.MOST)
	ArtLook.put(world, "")
	ActJuice.hit(Vector2(100, 100), 2)
	check(heard == ["hit"] and j.painter == had, "off: whoever did it before does it again")
	j.free()

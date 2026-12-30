extends WldBench
## Lamps that go out one after the other, what hangs and swings, the small lives, rooms of a place, and that nothing of it costs a jump of the light.

const VILLAGE: String = "res://kit/world/places/village"
const TOWER: String = "res://kit/world/places/tower"


func run() -> void:
	_list()
	_curves()
	await _village()
	await _strings()
	await _small()
	_words()
	_rooms()
	_moon()
	_carrier()
	_banks()
	_steps()


func _list() -> void:
	var l := WldLights.new()
	for x: float in [900.0, 100.0, 2000.0, 1500.0]:
		l.add(Vector2(x, 0))
	l.turn(false, 1.0)
	var order: Array = []
	var steps := 0
	while l.stirs and steps < 400:
		steps += 1
		for n in l.step():
			order.append(int(l.list[n].at.x))
	check(order == [100, 900, 1500, 2000], "they go out from left to right: %s" % [order])
	check(l.burning() == 0 and range(4).all(func(n: int) -> bool: return l.power(n) == 0.0), "and then not one shines")
	check(steps < 60 + WldLights.WAKES + WldLights.PUFFS + 10, "it ends: %d steps" % steps)
	l.turn(true, 0.5, 1600.0)
	order.clear()
	while l.stirs:
		for n in l.step():
			order.append(int(l.list[n].at.x))
	check(order == [1500, 2000, 900, 100], "from a spot they come on to both sides: %s" % [order])
	l.turn(false)
	check(l.burning() == 0 and l.power(2) == 0.0, "without seconds all at once")
	l.turn(true, 0.0, NAN, l.near(Vector2(100, 0), 50.0))
	check(l.burning() == 1 and l.power(1) == 1.0 and l.power(0) == 0.0, "only those near a spot")
	l.turn(true, 2.0)
	l.step()
	l.turn(false)
	for i in 200:
		l.step()
	check(l.burning() == 0, "a second word while they still wait wins")
	for i in 400:
		l.add(Vector2.ZERO)
	check(l.list.size() == WldLights.NONE and l.add(Vector2.ZERO) == WldLights.NONE, "more than the picture can hold are always bright, nothing breaks")


func _curves() -> void:
	check(WldLights.sinks(WldLights.FLARE / 2, 0) > 1.2, "a lamp flares up before it dies")
	check(WldLights.sinks(WldLights.FLARE + WldLights.SINKS, 3) == 0.0, "then it is dark")
	check(WldLights.wakes(WldLights.WAKES, 5) == 1.0 and WldLights.wakes(0, 5) < 0.2, "it wakes from dark to whole")


func _village() -> void:
	var p := WldPlace.open(root, VILLAGE, {"hour": 0.0})
	var told: Array = []
	p.lamp_changed.connect(func(at: Vector2, on: bool) -> void: told.append([at.x, on]))
	var lamp := p.lamps[0]
	var spot := Vector2(lamp.x, lamp.y + 60)
	var lit: Dictionary = p.light_at(spot)
	await frames(2)
	check(p.nearest_lamps().size() <= 8, "the shaders get eight lamps at most")
	p.lamps_on(false, 1.0)
	await frames(100)
	check(p.lights.burning() == 0 and told.size() == p.lights.list.size(), "each lamp says when it goes out: %d of %d" % [told.size(), p.lights.list.size()])
	var dark: Dictionary = p.light_at(spot)
	check(WldSee.bright(lit.key) > WldSee.bright(dark.key) and lit.key.r / lit.key.b > dark.key.r / dark.key.b, "who stands there is darker and colder then: %s %s" % [lit.key, dark.key])
	check(range(p.lamps.size()).all(func(i: int) -> bool: return p.lamp_power(i) == 0.0), "no lamp lights the ground any more")
	check(p.lamps_near(Vector2(lamp.x, lamp.y), 60.0, true) >= 1, "one comes on again")
	check(p.lamp_power(0) > 0.5, "and shines")
	p.free()
	p = WldPlace.open(root, VILLAGE, {"hour": 22.0, "lamps": false})
	check(p.lights.burning() == 0, "a place can begin in the dark")
	p.lamps_on(true)
	p.hour = 12.0
	check(p.lamplight() < 0.05, "at noon nobody needs them")
	p.weather = "rain"
	check(p.lamplight() > 0.3, "in the rain people light some")
	var most := 0.0                                                          # walking by, no lamp may switch on or off in the picture
	p.weather = "clear"
	p.hour = 0.0
	var was := {}
	for x in range(0, 3800, 10):
		p.corner = Vector2(x, 0)
		var now := {}
		for v: Vector4 in p.nearest_lamps():
			now[Vector2(v.x, v.y)] = v.w
		for at: Vector2 in was:
			if at.x > x - 200 and at.x < x + 2120:
				most = maxf(most, absf(float(now.get(at, 0.0)) - was[at]))
		was = now
	check(most < 0.12, "a lamp comes and goes softly while one walks by: %.3f" % most)
	p.free()


func _strings() -> void:
	near(WldStrings.hangs(Vector2.ZERO, Vector2(100, 0), 40.0, 0.5).y, 40.0, 0.01, "a string hangs by its sag in the middle")
	var p := WldPlace.open(root, VILLAGE)
	var s: Dictionary = p.strings.strings[0]
	check(s.things.size() >= 5, "things hang on it: %d" % s.things.size())
	await frames(5)
	var rest: float = s.things[2].angle
	var at: Vector2 = s.things[2].at
	var struck: Array = []
	p.strings.struck.connect(func(where: Vector2, what: String) -> void: struck.append(what))
	ActWorld.strike_walls(Rect2i(int(at.x) - 90, int(at.y) - 20, 100, 90), 5)
	await frames(8)
	check(struck.size() >= 1 and absf(s.things[2].angle - rest) > 0.2, "a stroke that meets it swings it: %.2f" % absf(s.things[2].angle - rest))
	var most := 0.0
	for i in 600:
		await physics_frame
		most = maxf(most, absf(s.things[2].angle))
	check(most <= WldStrings.MOST and absf(s.things[2].angle) < 0.3, "and it comes to rest again: %.2f" % s.things[2].angle)
	p.free()


func _small() -> void:
	var p := WldPlace.open(root, VILLAGE)
	var kinds := p.small.lives.map(func(l: Dictionary) -> String: return l.kind)
	for kind: String in ["cat", "duck", "frog", "hen", "heron"]:
		check(kind in kinds, "there is a " + kind)
	await frames(240)
	check(p.small.lives.all(func(l: Dictionary) -> bool: return is_finite(l.at.x) and absf(l.at.x - l.home.x) < 900.0), "all stay where they live")
	var frog: Dictionary = p.small.lives.filter(func(l: Dictionary) -> bool: return l.kind == "frog")[0]
	var a := ActBody.new()
	a.size = Vector2i(84, 240)
	root.add_child(a)
	a.place(Vector2(frog.at.x - 80, frog.at.y))
	a.vel = Vector2(6, 0)
	var was: float = frog.at.x
	await frames(50)
	check(absf(frog.at.x - was) > 40.0 or frog.state != "rests", "a frog jumps away from somebody")
	a.free()
	p.free()


func _words() -> void:
	var l := WldLevel.of_text("wide: 3000\nstart: 200\nground: 0 0, 3000 0\nhour: 19.5\nlamps: out\nlayers: hills near\nalong: 400\nstring: 100 500 700 480 lampions sag=70\nlife: frog 500\nlife: dragonfly 900 120 3")
	check(l.told.is_empty(), "the new words are known %s" % [l.told])
	check(l.hour == 19.5 and not l.lit and l.layers == ["hills", "near"] and l.along == 400, "hour, lamps, layers, along")
	check(l.strings.size() == 1 and l.strings[0].sag == 70.0 and l.lives[1].count == 3 and l.lives[0].y == INF, "a string and small lives")
	l = WldLevel.of_text("wide: 3000\nstart: 200\nground: 0 0, 3000 0\nstring: 100 500 700\nlife: dragon 200\nlamps: dark")
	check(l.told.size() == 3, "slips are told, nothing stops %s" % [l.told])


func _rooms() -> void:
	var home := "user://wld_rooms"
	DirAccess.make_dir_recursive_absolute(home + "/yard")
	for f in DirAccess.get_files_at(VILLAGE):
		if not f.ends_with(".import"):
			DirAccess.copy_absolute(VILLAGE.path_join(f), home.path_join(f))
	var f := FileAccess.open(home + "/yard/level.txt", FileAccess.WRITE)
	f.store_string("wide: 2400\nstart: 300\nhour: 20\nlamps: out\nlayers: hills\nground: 0 0 grass, 2400 0\nthing: lamp 900\nthing: willow 500")
	f.close()
	var whole := WldPlace.open(root, home)
	var room := WldPlace.open(root, home + "/yard")
	check(room.told.is_empty(), "a room takes the pictures of its place %s" % [room.told])
	check(room.level.wide == 2400 and room.hour == 20.0 and room.lights.burning() == 0, "and has its own ground, hour and lamps")
	check(room.sheets.size() == 2 and whole.sheets.size() > 2, "and shows only the sky and the layers it names: %d of %d" % [room.sheets.size(), whole.sheets.size()])
	check(room.book.bytes < whole.book.bytes, "so it needs less: %.1f of %.1f MB" % [room.book.bytes / 1048576.0, whole.book.bytes / 1048576.0])
	room.free()
	whole.free()


## The moon stands in the mist: figures are darker than usual there and their rim is stronger. By day nothing of it is seen.
func _moon() -> void:
	var p := WldPlace.open(root, TOWER, {"hour": 0.0})
	var at := Vector2(3000, 700)
	var with: Dictionary = p.light_at(at)
	p.book.data.mist = "dark"
	var without: Dictionary = p.light_at(at)
	check(WldSee.bright(with.key) < WldSee.bright(without.key) and WldSee.bright(with.rim) > WldSee.bright(without.rim), "before a moonlit mist they are darker with a brighter rim")
	p.book.data.mist = "moonlit"
	p.hour = 12.0
	var day: Dictionary = p.light_at(at)
	p.book.data.mist = "dark"
	check(day.key.is_equal_approx(p.light_at(at).key), "by day the word changes nothing")
	p.free()


func _carrier() -> void:
	var hole := "wide: 4000\nstart: 200\nground: 0 0, 1500 0\nground: 2500 0, 4000 0"
	for one: Array in [[hole, true], [hole + "\nat: carrier 2000 200", false], [hole + "\nat: carrier 3000 200", true]]:
		var g := WldGround.of(WldLevel.of_text(one[0]))
		root.add_child(g)
		var out: Array[String] = []
		WldSee._holes(g, out)
		check(out.any(func(s: String) -> bool: return "The hole from" in s) == one[1], "a wide hole is told, but not where something carries her: %s" % one[1])
		g.free()


## Water ends at a bank, not where its bed has a step; and at an open bank it laps over the painted face.
func _banks() -> void:
	for one: Array in [["ground: 0 0, 900 0\nground: 1000 -300, 3000 -300\nwater: 900 3000 -100", 1], ["ground: 0 0, 900 0\nground: 1500 0, 3000 0\nwater: 900 1500 -100", 2]]:
		var p := WldPlace.open(root, VILLAGE, {"level": WldLevel.of_text("wide: 3000\nstart: 200\n" + one[0])})
		var pool: ShaderMaterial = p._waters.filter(func(m: ShaderMaterial) -> bool: return not m.get_meta("far"))[0]
		check(pool.get_shader_parameter("cut_count") == one[1], "the water has %d banks: %s" % [one[1], pool.get_shader_parameter("cut_count")])
		var first: Vector2 = pool.get_shader_parameter("cuts")[0]
		check(first.y == 1.0 and first.x < 900.0 and first.x > 840.0, "and laps over the first one: %d" % int(first.x))
		p.free()


## Steps begin at the deck and reach down with their posts: at the water they stand well, high above it they float.
func _steps() -> void:
	for one: Array in [[30, false], [400, true]]:
		var book := WldBook.new()
		book.data = {"props": [{"id": "steps", "kind": "steps", "file": "", "box": [0, 0, 256, 306], "foot": [126, 83]}]}
		var g := WldGround.of(WldLevel.of_text("wide: 3000\nstart: 200\nground: 0 0, 1500 0\nground: 1502 -300, 3000 -300\nwater: 1500 3000 -140\nthing: steps 1630 back up=%d" % one[0]))
		var told := WldSee.check(g, book)
		check(told.any(func(t: String) -> bool: return "floats" in t) == one[1], "steps %d px over the deck: %s" % [one[0], str(told)])
		g.free()

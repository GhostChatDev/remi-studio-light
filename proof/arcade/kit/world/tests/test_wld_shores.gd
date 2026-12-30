extends WldBench
## What a judge has found once and must not come back: smoke with corners, boards cut in the middle of a plank, strings tied to the air, a string of lampions
## before the play, small lives in wrong places or in wrong weather, clouds of which only the rim is seen, lights without a streak in the water.

const AT: String = "res://kit/world/places/"


func run() -> void:
	_smoke()
	_boards()
	_words()
	_unseen()
	_sky()
	_ember()
	await _strings()
	await _water()
	await _lives()


## The words of the shader itself are tried: a puff is gone at the rim of its square, whatever the noise says there.
func _smoke() -> void:
	var text := FileAccess.get_file_as_string("res://kit/world/wld_smoke.gdshader")
	var from := text.find("float a = ") + 10
	var rule := text.substr(from, text.find(" * smoothstep(0.0, 0.03, age)", from) - from)
	var e := Expression.new()
	check(from > 10 and e.parse(rule, ["r", "n"]) == OK, "the cover of a puff can be read: " + rule)
	var worst := 0.0
	for r: float in [1.0, 1.1, 1.41]:
		for n: float in [0.0, 0.5, 1.0]:
			worst = maxf(worst, float(e.execute([r, n])))
	check(worst == 0.0, "smoke has no corners: at r 1 and beyond its cover is %.2f, for every noise" % worst)
	check(float(e.execute([0.2, 0.5])) > 0.9, "and in the middle it is whole")


## The joints of the planks lie under the ends of the boards at both sides, however long a deck is.
func _boards() -> void:
	var cuts := [40.0, 130.0, 215.0, 330.0, 420.0]
	var worst := 0.0
	var drawn := 0.0
	for long_ in range(300, 2600, 37):
		for side_: float in [1.0, -1.0]:
			var f := WldMaker.fit(cuts, 512.0, long_, 90.0, side_)
			for at: float in [90.0, long_ - 90.0]:
				var on := fposmod(f.x + at * f.y, 512.0)
				var off := INF
				for c: float in cuts:
					off = minf(off, minf(absf(on - c), 512.0 - absf(on - c)))
				worst = maxf(worst, off)
			if long_ > 700:
				drawn = maxf(drawn, absf(absf(f.y) - 1.0))
	check(worst < 1.0, "no plank is cut under a cap, %.2f px off at most" % worst)
	check(drawn < 0.12, "and the planks are hardly drawn out for it: %.2f" % drawn)
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	var bag := WldMaker.shuffled(9, dice)
	var sorted := bag.duplicate()
	sorted.sort()
	check(sorted == range(9) and bag != range(9), "finds in the earth come out of a bag, each one once: %s" % [bag])


func _words() -> void:
	var l := WldLevel.of_text("wide: 3000\nstart: 200\nground: 0 0, 3000 0\nshade: 900 300 0.2\nshade: 1900 300 -0.1\ndark: 2000 150\nledge: 400 200 700 unseen\nledge: 900 30 1200 unseen to=-110\nstring: 100 500 700 480 lampions far")
	check(l.told.is_empty(), "the words of shade, dark, unseen, to= and far are known %s" % [l.told])
	check(l.shades.size() == 2 and l.shades[1].much < 0.0 and l.is_dark(2100) and not l.is_dark(2200), "darker, lighter, and nobody at home")
	check(l.ledges[0].wears == "unseen" and l.strings[0].far, "a ledge on a painted thing, a string in the plane behind")
	check(WldLevel.of_text("wide: 900\nstart: 9\nground: 0 0, 900 0\nshade: 9\ndark: x").told.size() == 2, "slips are told")


## One stands on a painted thing: nothing is drawn there. And a stair is a ledge whose end is lower than its beginning.
func _unseen() -> void:
	lay("wide: 3000\nstart: 300\nground: 0 0, 3000 0\nledge: 600 200 900 unseen\nledge: 1200 0 1500 unseen to=180")
	near(ground.stands(750, -100000), ground.level.base - 200, 1, "it carries")
	near(ground.stands(1350, -100000), ground.level.base - 90, 6, "a stair is half as high in its middle")
	near(ground.way(750), ground.level.base, 0, "the way itself runs below it")
	body.place(Vector2(1210, ground.stands(1210, -100000)))
	var air := walk(40, 6.0)
	near(air, 0, 0, "one walks up the stair without leaving it")


func _sky() -> void:
	var text := FileAccess.get_file_as_string("res://kit/world/wld_sky.gdshader")
	var step := text.get_slice("const float STEP = ", 1).to_float()
	check(step >= 0.05 and "behind + STEP" in text and "float least = max(dark," in text, "at every hour, not only by night, the darkest part of a cloud is %.2f brighter than the sky behind it (its colours are measured in tools/pictures/tests/test_wld_sky.py)" % step)
	check(not "max(l, 0.46)" in text, "and no light is put on the rim alone")
	check("mix(0.6, 0.35, face_of_moon)" in text, "a cloud before the moon covers a third of it at most")


## A dying light is never still and never quite gone.
func _ember() -> void:
	var low := INF
	var high := 0.0
	var jump := 0.0
	var was := WldLights.creeps(0, 2)
	for i in range(1, 3000):
		var now := WldLights.creeps(i, 2)
		low = minf(low, now)
		high = maxf(high, now)
		jump = maxf(jump, absf(now - was))
		was = now
	check(low >= 0.45 and high > low + 0.4, "an ember creeps between %.2f and %.2f" % [low, high])
	check(jump < 0.08, "and does not flicker: %.3f a step" % jump)
	var l := WldLights.new()
	var n := l.add(Vector2.ZERO, "ember")
	var seen := {}
	for i in 200:
		l.step()
		seen[snappedf(l.power(n), 0.05)] = true
	check(seen.size() > 4, "in a place too")
	l.turn(false)
	for i in 400:
		l.step()
	near(l.power(n), 0.0, 0.01, "it can go out like all others")


func _strings() -> void:
	for name_: String in ["village", "tower", "meadow"]:
		var p := WldPlace.open(root, AT + name_)
		check(WldTies.loose(p.ground, p.book).is_empty(), "%s: every string is tied to something painted" % name_)
		if name_ == "village":
			var free := WldLevel.of_text(FileAccess.get_file_as_string(AT + "village/level.txt") + "\nstring: 900 1900 1500 1900 flags")
			var g := WldGround.of(free)
			var said := WldTies.loose(g, p.book)
			check(said.size() == 2 and "in the air" in said[0], "both ends of one that hangs in the sky are named %s" % [said])
			g.free()
			var high := WldGround.of(WldLevel.of_text(FileAccess.get_file_as_string(AT + "village/level.txt") + "\nledge: 900 1900 1200 unseen"))
			said = WldTies.loose(high, p.book)
			check(said.size() == 1 and "under her feet" in said[0], "an unseen ledge with no paint under it is named %s" % [said])
			high.free()
			check(p.level.strings.any(func(s: Dictionary) -> bool: return s.far) == (p.strings_far != null), "far strings hang in a plane of their own")
		p.free()
		await frames(1)


func _water() -> void:
	lay("wide: 3000\nstart: 300\nground: 0 0, 400 0, 400 -400, 2600 -400, 2600 0, 3000 0\nledge: 400 0 2600 wood\nledge: 700 300 1000 wood\nwater: 400 2600 -120")
	var s := WldShores.spans(ground)
	check(s.size() == 1 and s[0].to - s[0].from > 2100.0, "one long deck over open water, a short board is none")
	var p := WldPlace.open(root, AT + "meadow", {"level": WldLevel.of_text("wide: 3000\nstart: 300\nhour: 22\nground: 0 0, 700 0, 900 -90, 1900 -90, 2100 0, 3000 0\nwater: 700 2100 -20\nlamp: 1300 300\nlamp: 300 300")})
	var streaks := p.get_children().filter(func(n: Node) -> bool: return n is MeshInstance2D and (n as MeshInstance2D).material is ShaderMaterial and String(((n as MeshInstance2D).material as ShaderMaterial).shader.resource_path).ends_with("wld_streak.gdshader"))
	check(streaks.size() >= 1, "a light over the water has a streak in it")
	if not streaks.is_empty():
		var v: PackedVector2Array = ((streaks[0] as MeshInstance2D).mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var box := Rect2(v[0].x, v[0].y, 0, 0)
		for q in v:
			box = box.expand(Vector2(q.x, q.y))
		check(v.size() == 4 and box.has_point(Vector2(1300, box.get_center().y)) and box.size.y <= WldShores.LONGEST and box.size.y > 100.0, "only this one, under it, %d px long; the lamp on the bank has none" % int(box.size.y))
	p.free()
	await frames(1)


## Frogs, ducks and herons live on the ground and at the water, never on a ledge. Dragonflies keep 60 to 90 px over the way. In bad weather the ones with wings are gone.
func _lives() -> void:
	var words := "wide: 4000\nstart: 200\nground: 0 0, 1500 0, 1700 -140, 2300 -140, 2500 0, 4000 0\nwater: 1500 2500 -60\nledge: 700 260 1100 wood"
	for one: String in ["frog 900", "heron 900", "duck 2000", "frog 2000", "cat 900", "dragonfly 2000 400 3", "dragonfly 900 20 3", "butterfly 3000 100 3"]:
		words += "\nlife: " + one
	var p := WldPlace.open(root, AT + "village", {"level": WldLevel.of_text(words)})
	var g := p.ground
	var wrong := 0
	for l: Dictionary in p.small.lives:
		if l.kind in ["frog", "heron"]:
			wrong += int(absf(l.home.y - g.top(l.home.x)) > 2.0 or l.home.y > g.water(l.home.x) + 2.0)
	check(wrong == 0, "frog and heron sit on the ground or at the rim of the water, not on a ledge and not under water: %d wrong" % wrong)
	var low := INF
	var high := 0.0
	for i in 400:
		await physics_frame
		if i % 5 == 0:
			for l: Dictionary in p.small.lives:
				if l.kind == "dragonfly":
					var over: float = g.way(l.at.x) - l.at.y
					low = minf(low, over)
					high = maxf(high, over)
	check(low >= 50.0 and high <= 130.0, "dragonflies stay low over the way: %d to %d px" % [low, high])
	check(not p.small.bad_weather(), "in clear weather they are there")
	for w: String in ["rain", "snow", "storm"]:
		if WldPlace.WEATHERS.has(w):
			p.weather = w
			for i in 200:
				p._follow()
			check(p.small.bad_weather(), "%s: what has wings is gone, and the kite" % w)
	p.free()
	await frames(1)

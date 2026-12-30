extends WldBench
## What a player sees: nobody buried behind plants, no gap under the world, no stilt in the air, one sentence for one slip, a moon behind the hills, snow that grows.

const AT: String = "res://kit/world/places/"


func run() -> void:
	_water_by_itself()
	_once()
	_stilts()
	_edges()
	_gone()
	_seen()
	_runs()
	await _give_way()
	await _near()
	await _camera()
	_moon()
	await _snow()


func _water_by_itself() -> void:
	var l := WldLevel.of_text("wide: 3000\nstart: 300\nground: 0 0, 2100 0\nground: 2400 20, 3000 0")
	near(l.waters.size(), 1, 0, "a gap without water gets water")
	check(l.waters[0].from <= 2100 and l.waters[0].to >= 2400 and l.waters[0].y > l.base and l.waters[0].y < l.deep, "all across, under both banks and in the picture: %s" % l.waters[0])
	check(l.told.size() == 1 and "from 2100 to 2400 one sees under the world" in l.told[0] and "water: 2080 2420 -60" in l.told[0], "and says it, with the line to write: %s" % str(l.told))
	l = WldLevel.of_text("wide: 3000\nstart: 300\nwater: 2080 2420 -60\nground: 0 0, 2100 0\nground: 2400 20, 3000 0")
	check(l.waters.size() == 1 and l.told.is_empty(), "who has written water keeps his own")


func _once() -> void:
	var p := WldPlace.open(root, AT + "meadow", {"level": WldLevel.of_text("wide: 3000\nstart: 300\nground: 0 0 stone, 900 0 stone, 1500 0 grass, 1600 0 stone, 3000 0\nledge: 700 200 990 stone")})
	var about: Array = p.told.filter(func(t: String) -> bool: return "stone" in t)
	near(about.size(), 1, 0, "a ground that is not painted is told one time: %s" % str(p.told))
	p.free()


func _stilts() -> void:
	var book := WldBook.new()
	book.data = {"props": [{"id": "hut", "kind": "house", "box": [0, 0, 200, 300], "foot": [100, 220], "posts": [[-80, 80], [80, 80]]}]}
	var said := func(text: String) -> Array[String]:
		var g := WldGround.of(WldLevel.of_text("wide: 3000\nstart: 300\n" + text))
		var out := WldSee.check(g, book)
		g.free()
		return out
	check(said.call("ground: 0 0, 3000 0\nthing: hut 900").is_empty(), "a house on flat ground is well")
	check(said.call("ground: 0 0, 950 0, 1060 -260, 3000 -260\nthing: hut 930").any(func(t: String) -> bool: return "a stilt of \"hut\"" in t and "over the ground" in t), "a stilt that ends over a slope is told: %s" % str(said.call("ground: 0 0, 950 0, 1060 -260, 3000 -260\nthing: hut 930")))
	check(said.call("water: 940 1500 -60\nground: 0 0, 950 0, 1060 -260, 3000 -260\nthing: hut 930").is_empty(), "not when water hides its end")


func _edges() -> void:
	var book := WldBook.new()
	book.data = {"props": [{"id": "gate", "kind": "arch", "box": [0, 0, 400, 300], "foot": [200, 290], "low": [[-190, 4], [0, 4], [190, 4]]}]}
	for one: Array in [[1500, false], [1900, true]]:
		var g := WldGround.of(WldLevel.of_text("wide: 3000\nstart: 300\nwater: 1980 2420 -60\nground: 0 0, 2000 0\nground: 2400 0, 3000 0\nthing: gate %d" % one[0]))
		check(WldSee.check(g, book).any(func(t: String) -> bool: return "sticks out over the edge" in t) == one[1], "a gate at %d, the edge at 2000: %s" % [one[0], str(WldSee.check(g, book))])
		g.free()


func _gone() -> void:
	lay("wide: 3000\nstart: 300\nground: 0 0, 2100 0\nground: 2400 0, 3000 0", 1900)
	near(WldSee.gone(body, ground, 1900).length(), 0, 0, "who stands there is there")
	body.position.y = 2000
	check(WldSee.gone(body, ground, 1900) == "fell into the hole at 2100", "who fell is told with the hole: " + WldSee.gone(body, ground, 1900))
	var foe: Variant = Node2D.new()
	foe.free()
	check(WldSee.gone(foe, ground, 2380) == "fell into the hole at 2100", "also when he was taken away meanwhile: " + WldSee.gone(foe, ground, 2380))
	body.free()
	ground.free()


func _seen() -> void:
	var bare := Image.create_empty(200, 200, false, Image.FORMAT_RGB8)
	bare.fill(Color(0.7, 0.7, 0.7))
	var with: Image = bare.duplicate()
	with.fill_rect(Rect2i(60, 40, 80, 160), Color(0.2, 0.1, 0.1))
	for one: Array in [[0, 1.0, "free"], [80, 0.5, "half behind a bush"], [160, 0.0, "all of it"]]:
		var bush_with: Image = with.duplicate()
		var bush_bare: Image = bare.duplicate()
		for img: Image in [bush_with, bush_bare]:
			img.fill_rect(Rect2i(0, 200 - one[0], 200, one[0]), Color(0.1, 0.3, 0.1))
		near(WldSee.seen(bush_with, bush_bare, with, bare, Rect2i(0, 0, 200, 200)), one[1], 0.05, "how much of a figure is seen: " + one[2])
	var thin: Image = bare.duplicate()
	thin.fill_rect(Rect2i(60, 40, 80, 160), Color(0.7, 0.7, 0.7).lerp(Color(0.2, 0.1, 0.1), 0.65))
	near(WldSee.seen(thin, bare, with, bare, Rect2i(0, 0, 200, 200)), 1.0, 0.0, "behind a faded bush she counts as seen")


func _runs() -> void:
	var l := WldLevel.of_text("wide: 3000\nstart: 300\nground: 200 0 stone, 1000 0, 1000 200 grass, 1500 200 path, 1800 200 wood, 2100 200 grass, 2100 60, 2900 60")
	var g := WldGround.of(l)
	var got := WldMaker.runs(g.pieces[0]).map(func(r: Dictionary) -> String: return "%s:%s:%s" % [r.a, g.pieces[0].wears[r.from], r.b])
	check(got == ["open:stone:foot", "top:grass:", "melt:path:deck", "deck:wood:deck", "deck:grass:top", "foot:grass:open"] or got == ["open:stone:foot", "top:grass:", "melt:path:deck", "melt:wood:top", "foot:grass:open"], "each run knows how it ends: %s" % str(got))
	g.free()
	g = WldGround.of(WldLevel.of_text("wide: 3000\nstart: 300\nground: 0 0, 1000 0, 1200 170, 2000 170, 2020 0, 3000 0"))
	got = WldMaker.runs(g.pieces[0]).map(func(r: Dictionary) -> String: return "%s:%s" % [r.a, r.b])
	check(got == [":top", "foot:"], "a steep bank is painted as a slope, a step as a wall: %s" % str(got))
	g.free()


func _give_way() -> void:
	var p := WldPlace.open(root, AT + "meadow", {"level": WldLevel.of_text("wide: 3000\nstart: 300\nground: 0 0, 3000 0\nthing: reeds 1200 front\nthing: lily 2000 front\nthing: reeds 2500 back")})
	near(p.fronts.size(), 2, 0, "what stands before the play is known")
	var reeds: Dictionary = p.fronts[0]
	var lily: Dictionary = p.fronts[1]
	var a := ActBody.new()
	a.size = Vector2i(84, 240)
	root.add_child(a)
	a.place(Vector2(1200, p.ground.top(1200)))
	await frames(10)
	near(reeds.now, WldPlace.SEEN, 0.08, "with somebody behind it, it gives way within 0.15 s")
	near(lily.now, 1.0, 0.0, "the one nobody stands behind does not")
	a.place(Vector2(600, p.ground.top(600)))
	await frames(9)
	check(reeds.now > 0.5 and reeds.now < 0.9, "it comes back slower: %.2f" % reeds.now)
	await frames(12)
	near(reeds.now, 1.0, 0.0, "and is whole after 0.3 s")
	a.place(Vector2(2000, p.ground.top(2000)))
	await frames(12)
	near(lily.now, 1.0, 0.0, "low things hide nobody and stay")
	a.free()
	p.free()


func _near() -> void:
	var p := WldPlace.open(root, AT + "meadow", {"level": WldLevel.of_text("wide: 5000\nstart: 300\nground: 0 0, 3000 0\nwater: 2980 3520 -60\nground: 3500 0, 5000 0")})
	p.corner = Vector2(500, 0)
	near(p.near_sinks(960, 170), 1.0, 0.0, "in the middle of the picture no plant stands before the eye")
	near(p.near_sinks(120, 170), 0.0, 0.0, "at the side it stands whole")
	p.corner = Vector2(3100, 0)
	near(p.near_sinks(120, 170), 1.0, 0.0, "over water it is left out")
	var last := p.near_sinks(-300, 170)
	var jump := 0.0
	for x in range(-300, 2300, 8):
		jump = maxf(jump, absf(p.near_sinks(x, 170) - last))
		last = p.near_sinks(x, 170)
	check(jump < 0.45, "it does not jump: %.2f" % jump)
	await frames(1)
	p.free()


func _camera() -> void:
	ActInput.setup()
	var view := ActPixelView.new(Vector2i(1920, 1080))
	root.add_child(view)
	await frames(2)
	var p := WldPlace.open(view.world, AT + "meadow", {"level": WldLevel.of_text("wide: 5760\nstart: 300\nground: 0 0, 800 0, 1200 220, 5760 220")})
	var a := ActHero.new()
	view.world.add_child(a)
	var cam := ActCamera.new()
	view.world.add_child(cam)
	var feet := {}
	for lift: float in [0.0, 80.0]:
		p.lift = lift
		a.place(Vector2(3500, p.ground.top(3500)))
		cam.follow(a)
		await frames(130)
		feet[lift] = a.position.y - p.corner.y
	near(feet[80.0] - feet[0.0], 80, 12, "on high ground the feet stand 80 px lower on the picture: %s" % str(feet))
	check(feet[80.0] < 900, "and there is still ground under them")
	cam.limits = Rect2i(0, 0, 5760, 1080)
	await frames(3)
	check(cam.limits == Rect2i(0, 0, 5760, 1080), "limits that the game has set are left alone")
	view.free()


func _moon() -> void:
	var p := WldPlace.open(root, AT + "tower")
	var last: Vector2
	var was := 0.0
	var worst := 0.0
	var low := 0.0
	for i in 481:
		p.hour = i * 0.05
		var face := 1.0 if p.now.moon > 0.5 else 0.0
		if i > 0 and face == was:
			worst = maxf(worst, absf(p.sun_at().y - last.y))
		elif i > 0:
			low = maxf(low, 700.0 - minf(p.sun_at().y, last.y))
		last = p.sun_at()
		was = face
	check(worst < 30.0, "sun and moon wander without a jump: %.1f px" % worst)
	check(low <= 0.0, "and change places behind the hills")
	p.hour = 0.0
	check(p.sun_at().y < 260.0, "at midnight the moon stands high: %.0f" % p.sun_at().y)
	p.free()


func _snow() -> void:
	var p := WldPlace.open(root, AT + "village")
	near(p.snow, 0.0, 0.0, "no snow by day")
	p.weather = "snow"
	await frames(30)
	check(p.snow > 0.0 and p.snow < 0.1, "snow grows slowly: %.3f" % p.snow)
	p.snow = 1.0
	p.weather = "clear"
	await frames(30)
	check(p.snow < 1.0, "and melts")
	p.free()
	p = WldPlace.open(root, AT + "village", {"weather": "snow"})
	near(p.snow, 1.0, 0.0, "a place that opens in snow has had some already")
	p.free()

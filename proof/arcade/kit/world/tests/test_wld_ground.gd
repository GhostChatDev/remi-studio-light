extends WldBench
## Slopes, gaps, steps, ledges: a body goes over them and never sinks in, hangs or trembles.


func run() -> void:
	_level()
	_slopes()
	_walls()
	await _hero()
	_gaps()
	_ledges()
	_ends()
	await _scene()


func _level() -> void:
	var l := WldLevel.of_text("wide: 4000\nground: 0 0 grass, 900 0 path, 1200 80\ngrund: 1 2\nground: 1400 80 gras, 4000 0\nledge: 1\nthing: willow 500 bak flip size=1.2\nat: chest 700\nwater: 1100 1500 -40\nground: 300 0, 200 0\nthing: x")
	near(l.told.size(), 8, 0, "seven slips and no start are told: " + str(l.told))
	check(l.told[0].begins_with("line 3") and "Did you mean \"ground\"" in l.told[0], "a wrong word is told with its line and what was meant")
	check("Did you mean \"grass\"" in l.told[1], "a wrong ground too")
	check(l.things[0].flip and l.things[0].size == 1.2 and l.things[0].lane == "back", "what was right in a line with a slip counts")
	near(l.waters[0].y, l.base + 40, 0, "heights count up from the base line")
	l = WldLevel.of_text("wide: 900\nstart: 9\nground: 0 0 grass, 300 50\nground: 300 50 wood, 600 50 path, 900 0")
	check(l.grounds.size() == 1 and l.grounds[0].wears == ["grass", "wood", "path", "path"], "a ground that begins where the last one ends goes on with it: %s" % str(l.grounds))
	lay(FLAT + "\nat: chest 700\nat: chest 900 200")
	near(ground.spawn("chest").y, ground.level.base, 0, "a name without a height stands on the ground")
	near(ground.spawn("chest", 1).y, ground.level.base - 200, 0, "and with one hangs there")
	check(ground.spawn("P") == Vector2(300, ground.level.base), "the hero starts where the text says")


func _slopes() -> void:
	lay("wide: 5000\nstart: 300\nground: 0 0, 800 0, 1200 240, 1700 240, 2200 -100, 5000 -100")
	for speed: float in [3.0, 9.0, 17.0]:
		body.place(Vector2(300, ground.stands(300, -100000)))
		var worst := 0.0
		var air := 0
		for i in int(2300 / speed):
			air += walk(1, speed)
			worst = maxf(worst, absf(body.position.y - ground.top(body.position.x)))
		near(air, 0, 0, "it stays on the ground uphill and downhill at %d px a step" % speed)
		check(worst <= 14.0, "and its feet are on the line, %.0f px off at most" % worst)
		check(body.position.x > 2200, "and it got over: %d" % body.position.x)
		air = 0
		for i in int(2000 / speed):
			air += walk(1, -speed)
		near(air, 0, 0, "and back")
	body.place(Vector2(1000, ground.stands(1000, -100000)))
	near(walk(40, 0.0), 0, 0, "it stands still on a slope")
	near(body.position.x, 1000, 0, "and does not slide")
	check(ground.slope(1000) < -0.4 and ground.slope(1950) > 0.4, "the slope can be asked, up is minus")
	var air_ := walk(60, 8.0, 18.0)
	check(air_ > 12 and body.on_floor, "it jumps off a slope and lands again, %d steps in the air" % air_)


func _walls() -> void:
	lay("wide: 3000\nstart: 300\nground: 0 0, 900 0, 900 200, 1500 200, 1500 170, 3000 170")
	walk(200, 8.0)
	check(body.position.x < 900 and body.wall == 1, "a wall of 200 px stops it: %d" % body.position.x)
	walk(60, 8.0, 24.0)
	check(body.position.x > 900 and body.on_floor and int(body.position.y) == ground.level.base - 200, "a jump brings it up")
	var before := body.position.x
	walk(100, 8.0)
	check(body.position.x > before + 700, "a step of 30 px down does not hold it")
	walk(60, -8.0)
	check(body.position.y > 0 and body.position.x < 1700, "nor up again")


## A hero looks for walls himself before he sets his foot. A hill is none: he walks over it without one jump, slowly and fast, and back.
func _hero() -> void:
	ActInput.setup()
	for wide_: int in [104, 60]:
		for part: float in [1.0, 0.35]:
			lay("wide: 5000\nstart: 300\nground: 0 0, 700 0, 1000 200, 1300 200, 1500 60, 1700 60, 1900 90, 2300 90, 2300 300, 5000 300")
			body.position = Vector2(300, -5000)
			var h := ActHero.new()
			h.feel = ActFeel.preset("blade")
			h.feel.size = Vector2i(wide_, 240)
			h.feel.run_speed = 9.0 * part
			root.add_child(h)
			var way := [ActInput.RIGHT]
			h.control = func() -> int: return way[0]
			h.place(Vector2(300, ground.stands(300, -100000)))
			var air := 0
			for i in int(270 / part):
				await physics_frame
				air += int(not h.on_floor)
			check(absf(h.position.x - (2300 - wide_ / 2)) < 12.0, "a hero %d px wide walks over the hills and stops at the wall: %d" % [wide_, h.position.x])
			way[0] = ActInput.LEFT
			for i in int(230 / part):
				await physics_frame
				air += int(not h.on_floor)
			check(h.position.x < 600.0 and air == 0, "and back, never in the air: %d, %d steps" % [h.position.x, air])
			h.free()


func _gaps() -> void:
	lay("wide: 3000\nstart: 300\nground: 0 0, 900 0\nground: 1200 0, 3000 0")
	near(ground.top(1000), WldGround.NOTHING, 0, "a gap has no ground")
	walk(150, 8.0)
	check(body.position.y > ground.level.deep + 100, "who walks into it falls: %d" % body.position.y)
	body.place(Vector2(700, ground.level.base))
	walk(20, 9.0)
	walk(45, 9.0, 22.0)
	check(body.position.x > 1200 and body.on_floor, "who jumps comes over: %s" % body.position)
	check(body.ground_ahead(1, 10), "the ground ahead can be asked, for foes")
	body.place(Vector2(840, ground.level.base))
	check(not body.ground_ahead(1, 60), "and the gap")


func _ledges() -> void:
	lay(FLAT + "\nledge: 600 260 1100 wood\nground: 0 0", 800)
	walk(70, 0.0, 28.0)
	near(body.position.y, ground.level.base - 260, 0, "it jumps up through a ledge and stands on it")
	check(body.on_floor and body.stands_on == "wood", "and knows that it is wood: " + body.stands_on)
	body.drop = 12
	body.vel = Vector2.ZERO
	for i in 40:
		body.drop = maxi(body.drop - 1, 0)
		body.vel.y += 1.2
		body.move(body.vel)
	near(body.position.y, ground.level.base, 0, "and drops through it")
	check(body.stands_on == "grass", "onto grass")
	near(ground.stands(800, ground.level.base - 400), ground.level.base - 260, 0, "the first floor under a height is the ledge")
	lay("wide: 3000\nstart: 300\nground: 0 0 grass, 900 0 wood, 1500 60 grass, 3000 60")
	var air := 0
	for i in 180:
		air += walk(1, 9.0)
	near(air, 0, 0, "a slanting deck between two banks is walked over")
	check(body.position.x > 1600, "to the other bank")


func _ends() -> void:
	lay(FLAT)
	walk(120, -8.0)
	check(body.position.x >= 40, "the left end is a wall")
	walk(500, 9.0)
	check(body.position.x <= 2960, "and the right one")
	check(ground.kind(3, 3) == ActMap.AIR and not ground.spikes(body.box()), "it has no tiles")
	var got: Array = []
	ground.struck.connect(func(r: Rect2i) -> void: got.append(r))
	ActWorld.strike_walls(Rect2i(500, 700, 100, 100), 1)
	near(got.size(), 1, 0, "a blow is told")


## With the fight of kit combo, if the project has it: hero and foes stand on the slopes.
func _scene() -> void:
	if not ResourceLoader.exists("res://kit/combo/cmb_scene.gd"):
		return
	body.free()
	ground.free()
	ground = WldGround.of(WldLevel.of_text("wide: 5000\nstart: 900\nground: 0 0, 800 0, 1300 220, 1800 220, 2300 0, 5000 0"))
	var s: RefCounted = load("res://kit/combo/cmb_scene.gd").call("make", root, ground, {"camera": false, "feel": false})
	var foes: Array = [s.foe("grunt", Vector2(1500, ground.top(1500))), s.foe("plated", Vector2(2000, ground.top(2000)))]
	s.play("mixed")
	var under := 0
	for i in 900:
		await physics_frame
		for a: Variant in [s.hero] + foes:
			if is_instance_valid(a) and a.position.y > ground.top(a.position.x) + 26:
				under += 1
	near(under, 0, 0, "in 15 seconds of a fight on a hill nobody sinks into it")
	check(s.hero.position.x > 0 and s.hero.position.x < 5000, "and nobody leaves the place")
	s.clear()
	ground = null
	body = null

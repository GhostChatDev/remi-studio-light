extends WldBench
## The three places, their light, their weather, what answers in them, and what the check says.

const PLACES: Array[String] = ["meadow", "village", "tower"]
const AT: String = "res://kit/world/places/"


func run() -> void:
	_hours()
	for name_ in PLACES:
		await _whole(name_)
	await _life()
	await _light()
	_broken()
	_checks()
	_see()


func _hours() -> void:
	var h := WldHours.open()
	check(h.problems.is_empty() and h.rows.size() >= 6, "the table of the day can be read")
	var last := h.at(0.0)
	var jump := 0.0
	for i in range(1, 481):
		var now := h.at(i * 0.05)
		for word: String in ["sky", "key", "shade", "haze", "people"]:
			var d: Color = now[word] - last[word]
			jump = maxf(jump, maxf(absf(d.r), maxf(absf(d.g), absf(d.b))))
		last = now
	check(jump < 0.06, "the day goes by without a jump of the light: %.3f" % jump)
	check(h.at(24.0).key == h.at(0.0).key, "and ends where it began")
	check(h.at(12).key_power > h.at(0).key_power and h.at(0).stars > 0.9 and h.at(12).stars == 0.0, "noon is bright, the night has stars")
	var row: Color = h.rows.filter(func(r: Dictionary) -> bool: return r.at == 10.0)[0].key
	near(absf(h.at(10.0).key.r - row.r) + absf(h.at(10.0).key.b - row.b), 0.0, 0.002, "a row of the table is met exactly")


func _open(name_: String, options: Dictionary = {}) -> WldPlace:
	return WldPlace.open(root, name_ if "/" in name_ else AT + name_, options)


func _whole(name_: String) -> void:
	var start := Time.get_ticks_msec()
	var p := _open(name_)
	print("%s: %d ms, %.1f MB" % [name_, Time.get_ticks_msec() - start, p.book.bytes / 1048576.0])
	check(p.told.is_empty(), "%s: nothing is wrong in its files %s" % [name_, p.told])
	var said := WldSee.check(p.ground, p.book)
	check(said.is_empty(), "%s: the check has nothing to say %s" % [name_, said])
	check(p.book.bytes / 1048576.0 < 90.0, "%s: %.1f MB of pictures, under 90" % [name_, p.book.bytes / 1048576.0])
	check(p.level.wide >= 3 * 1900, "%s: three pictures wide" % name_)
	var whole := p.book.bytes
	for w: String in WldPlace.WEATHERS:
		p.weather = w
		for h in 24:
			p.hour = h
	await frames(3)
	p.free()
	p = _open(name_, {"smaller": 2, "calm": true})
	check(p.book.bytes < whole * 0.3, "%s: small it needs %.1f MB" % [name_, p.book.bytes / 1048576.0])
	check(p.blows() < 0.35, "%s: calm, the wind is gentle" % name_)
	p.free()


func _life() -> void:
	var p := _open("meadow")
	var a := ActBody.new()
	a.size = Vector2i(84, 240)
	root.add_child(a)
	a.place(Vector2(500, p.ground.top(500)))
	await frames(2)
	for i in 30:
		a.vel.x = 6.0
		a.move(a.vel)
		await physics_frame
	var i_ := int(a.position.x) / WldLife.CELL
	check(p.life.pushed[i_ + 2] > 0.15, "the grass before her leans away: %.2f" % p.life.pushed[i_ + 2])
	a.vel = Vector2.ZERO
	await frames(150)
	check(absf(p.life.pushed[i_ + 2]) < 0.05, "and stands up again")
	ActWorld.strike_walls(Rect2i(700, p.ground.top(700) - 60, 160, 80), 5)
	check(p.life.cuts > 4 and p.life.fresh[720 / WldLife.CELL] < 0.1, "a blow cuts it")
	p.life.cuts = 0
	ActWorld.strike_walls(Rect2i(700, p.ground.top(700) - 400, 160, 80), 5)
	near(p.life.cuts, 0, 0, "a blow high in the air does not")
	await frames(10)
	check(p.life.fresh[720 / WldLife.CELL] < 0.1, "it does not grow back at once")
	var birds := p.life.birds.size()
	check(birds > 3 and p.life.birds.all(func(b: Array) -> bool: return not b[3]), "birds sit on the ground")
	a.place(Vector2(1400, p.ground.top(1400)))
	for i in 20:
		a.vel.x = 3.0
		a.move(a.vel)
		await physics_frame
	check(p.life.birds.any(func(b: Array) -> bool: return b[3]), "and fly up when somebody comes")
	a.place(Vector2(2560, p.ground.top(2560)))
	a.vel.y = 8.0
	await frames(3)
	check(p.life.rings.size() > 0, "rings under feet in the water")
	await frames(120)
	check(p.life.rings.size() < 12, "and they go")
	a.free()
	p.free()


func _light() -> void:
	var p := _open("village", {"hour": 12})
	var day := p.light_at(Vector2(800, 700))
	p.hour = 0.0
	var night := p.light_at(Vector2(700, 700))
	check(WldSee.bright(day.key) > WldSee.bright(night.key) + 0.1, "by day the light on people is brighter than at night: %.2f, %.2f" % [WldSee.bright(day.key), WldSee.bright(night.key)])
	check(day.way.x < 0 and day.way.y < 0, "it comes from the left and above")
	var lamp: Vector3 = p.lamps[0]
	var by := p.light_at(Vector2(lamp.x + 60, lamp.y + 160))
	check(by.key.r - by.key.b > p.now.people.r - p.now.people.b + 0.1, "beside a lamp it is warm")
	var worst := 0.0
	var last := p.light_at(Vector2(lamp.x - 900, lamp.y + 160))
	for x in range(int(lamp.x) - 900, int(lamp.x) + 900, 8):
		var l := p.light_at(Vector2(x, lamp.y + 160))
		worst = maxf(worst, absf(l.key.r - last.key.r) + absf(l.key.b - last.key.b))
		last = l
	check(worst < 0.05, "walking by a lamp, the light on her does not jump: %.3f" % worst)
	var a := ActBody.new()
	root.add_child(a)
	a.place(Vector2(lamp.x, lamp.y + 200))
	var skin := LitSkin.new()
	a.set_skin(skin)
	await frames(8)
	check(skin.calls > 0 and skin.key.r > skin.key.b, "a painted skin is lit without a word")
	p.pass_time(2.0)
	await frames(60)
	near(p.hour, 12.0, 0.8, "half a day goes by in half the time")
	p.weather = "sunshine"
	check(p.weather == "clear" and "sunshine" in p.told[-1], "a weather that is not known is told")
	a.free()
	p.free()


func _broken() -> void:
	var p := _open("res://no/such/place")
	check(p.told.size() >= 2 and "place.py paint" in str(p.told), "a place that is not there says how to paint it, and nothing stops: %d" % p.told.size())
	check(p.ground.top(500) < WldGround.NOTHING, "and there is a flat ground")
	p.free()


func _checks() -> void:
	var book := WldBook.new()
	book.data = {"props": [{"id": "rock", "kind": "rock", "box": [0, 0, 300, 100], "foot": [150, 90]}]}
	for one: Array in [["ground: 0 0, 900 0\nground: 1700 0, 3000 0", "The hole from 9"], ["ground: 0 0, 900 0\nground: 920 0, 3000 0", "crack"], ["ground: 0 0, 900 0, 900 700, 3000 700", "The wall at 900"], ["ground: 0 0, 3000 0\nledge: 900 800 1200", "Nobody can jump"],
			["ground: 0 0, 3000 0\nthing: rock 500 up=200", "floats"], ["ground: 0 0, 3000 0\nthing: rock 500\nthing: rock 1000", "both in one picture"], ["ground: 400 0, 3000 0\nstart: 100", "over a hole"], ["ground: 0 0, 3000 0\nthing: rok 500", "there is no thing"]]:
		var level := WldLevel.of_text("wide: 3000\nstart: 300\n" + one[0])
		var said := _said(level, book)
		check(said.any(func(t: String) -> bool: return one[1] in t), "the check finds: %s  %s" % [one[1], said])
	check(_said(WldLevel.of_text(FLAT + "\nthing: rock 500\nthing: rock 1000 flip"), book).is_empty(), "and says nothing when all is well")


func _said(level: WldLevel, book: WldBook) -> Array[String]:
	var g := WldGround.of(level)
	var said := WldSee.check(g, book)
	g.free()
	return said


func _see() -> void:
	for one: Array in [[0.5, 0.52, "is lost"], [0.5, 0.61, "only just"], [0.5, 0.9, "stands out well"], [0.5, 0.1, "darker"]]:
		var bare := Image.create_empty(400, 400, false, Image.FORMAT_RGB8)
		bare.fill(Color(one[0], one[0], one[0]))
		var with: Image = bare.duplicate()
		with.fill_rect(Rect2i(150, 120, 80, 200), Color(one[1] + 0.06, one[1], one[1] - 0.06))
		var said := WldSee.stands_out(with, bare, Rect2i(60, 60, 280, 300))
		check(one[2] in said.words, "%.2f before %.2f: %s" % [one[1], one[0], said.words])


class LitSkin:
	extends Node2D
	var calls: int = 0
	var key: Color

	func light(k: Color, _rim: Color, _way: Vector2 = Vector2.ZERO, _shade: Color = Color.BLACK) -> void:
		calls += 1
		key = k

class_name WldSmall
extends Node2D
## Small lives of a place, each with a will of its own: a cat that looks after you, ducks, frogs that jump away, dragonflies, butterflies by day, moths round the lamps by night, a kite, a heron, fish that leap, hens, a mouse, a snail.
## In level.txt:   life: cat 1200 430        x, and the height over the base line; without a height it is on the ground, or on the water
##                 life: dragonfly 2700 180 3        and how many
## Without a height a frog, a duck or a heron sits on the ground or at the rim of the water, never on a ledge; dragonflies always keep 60 to 90 px over the way.
## In rain and snow the ones with wings and the kite are gone, and a cat comes down under the eaves.
## In place.txt:   hangs: yes        (their pictures are on the same page as what hangs on strings)
## place.small.lives is the list, a test or a game may ask where one is.

const KINDS: Array[String] = ["cat", "cat_lies", "duck", "frog", "dragonfly", "butterfly", "moth", "kite", "heron", "fish", "hen", "mouse", "snail"]
const LOW: Array[String] = ["frog", "duck", "heron", "hen", "snail", "mouse"]
const NEAR: float = 230.0             # px at which the shy ones go
const SIZE: Dictionary = {"cat": 0.86, "cat_lies": 0.86, "duck": 0.80, "frog": 0.52, "dragonfly": 0.52, "butterfly": 0.55, "moth": 0.42, "kite": 1.0, "heron": 1.35, "fish": 0.62, "hen": 0.80, "mouse": 0.44, "snail": 0.40, "bird": 0.50}
const ONTO: float = 13.0              # px higher on planks: their upper side is seen from above, and who sits on them sits in its middle
const LEAP: float = 70.0              # px a fish leaps out of the water at most
const APART: float = 200.0            # px a fish keeps from a heron
const OFF: float = 105.0              # px that butterflies, moths and hens keep from the middle of a figure
const INSIDE: float = 66.0            # px a cat keeps from the ends of what it sits on

var lives: Array[Dictionary] = []     # {"kind", "at", "home", "vel", "way": 1 right, "beat", "wait", "state", "wing"}
var _place: WldPlace
var _parts: Dictionary = {}
var _paint: Texture2D
var _page: Vector2 = Vector2.ONE
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _v: PackedVector2Array
var _uv: PackedVector2Array
var _c: PackedColorArray
var _i: PackedInt32Array
var _lines: Node2D


static func make(place: WldPlace, of_seed: int) -> WldSmall:
	var s := WldSmall.new()
	s._place = place
	s._rng.seed = of_seed + 31
	s.z_as_relative = false
	s.z_index = WldPlace.Z.small
	var d: Dictionary = place.book.data.get("hangs", {})
	s._parts = d.get("parts", {})
	if not d.is_empty() and not (place.level.lives.is_empty() and place.level.birds.is_empty()):
		s._paint = place.book.texture(String(d.file))
	elif not place.level.lives.is_empty():
		place.book.problems.append("level.txt, line %d, wants a small life, but the pictures for it are not painted. Write  hangs: yes  in place.txt and paint the place again" % int(place.level.lives[0].line))
	if s._paint != null:
		s._page = Vector2(s._paint.get_size()) * place.book.smaller
		var m := place.material("wld_mesh")
		m.set_shader_parameter("light", place.book.light_of(String(d.file)))
		s.material = m
		for one: Dictionary in place.level.lives:
			for k in one.count:
				s._born(one, k)
	s._lines = Node2D.new()
	s._lines.show_behind_parent = true
	s._lines.draw.connect(s._draw_lines)
	s.add_child(s._lines)
	place.add_child(s)
	return s


func _born(one: Dictionary, k: int) -> void:
	var x: float = one.x + (0.0 if k == 0 else _rng.randf_range(-1, 1) * 90.0 * one.count)
	var y: float = one.y
	if y == INF:
		var water := _place.ground.water(x)
		var ground := _place.ground.stands(x, -WldGround.NOTHING)
		if one.kind in LOW:
			var at_ := shore(_place.ground, x) if one.kind == "frog" else Vector2(x, _place.ground.way(x))
			x = at_.x
			ground = int(at_.y)
		y = water if water < WldGround.NOTHING and (water < ground or one.kind in ["duck", "fish", "heron"]) else ground
		if one.kind in ["dragonfly", "butterfly", "moth"]:
			y -= _rng.randf_range(90, 190)
	if one.kind == "dragonfly":
		y = _place.ground.way(x) - _rng.randf_range(60, 90)
	var at := Vector2(x, y)
	lives.append({"kind": one.kind, "at": at, "home": at, "vel": Vector2.ZERO, "way": 1.0 if _rng.randf() < 0.5 else -1.0, "beat": _rng.randf() * 10.0, "wait": _rng.randi_range(40, 260), "state": "rests", "to": at,
		"wing": "wing_white" if one.kind == "moth" else ["wing_gold", "wing_blue", "wing_white"][k % 3], "turn": 0.0, "born": lives.size()})
	if one.kind in ["cat", "cat_lies"]:
		var l: Dictionary = lives.back()
		l.sits = rest(_place.ground, x, y)
		l.dry = rest(_place.ground, x, INF)
		l.at = Vector2(l.sits.x, l.sits.y)


## A good place for a cat near x: whole INSIDE px of floor on both sides of it, no step in between. y INF: down on the way. -> x, y, and how it leans
static func rest(ground: WldGround, x: float, y: float) -> Vector3:
	var floor_at := func(at: float) -> float:
		if at < 0.0 or at > ground.level.wide:
			return WldGround.NOTHING
		if y == INF:
			return WldGround.NOTHING if ground.water(at) <= ground.way(at) else float(ground.way(at))
		return ground.stands(at, y - 30.0)
	if y != INF and [-INSIDE, 0.0, INSIDE].all(func(d: float) -> bool: return absf(floor_at.call(x + d) - y) > 34.0):
		return Vector3(x, y, 0.0)                                              # on a roof or a wall: whoever wrote the place knows where
	for d in range(0, 700, 6):
		for at: float in [x + d, x - d]:
			var a: float = floor_at.call(at - 30.0)
			var b: float = floor_at.call(at + 30.0)
			var good := absf(b - a) < 13.0 and a < WldGround.NOTHING and (y == INF or absf(a - y) < 34.0)
			for k in range(-5, 6):
				good = good and absf(floor_at.call(at + INSIDE * k / 5.0) - lerpf(a, b, (INSIDE * k / 5.0 + 30.0) / 60.0)) < 5.0
			if good:
				return Vector3(at, (a + b) * 0.5, atan2(b - a, 60.0))
	return Vector3(x, y if y != INF else float(ground.way(x)), 0.0)


## How much higher somebody small is drawn who sits there: 0 on earth and on a roof.
func on_planks(x: float, y: float) -> float:
	for b: Dictionary in _place.ground.boards:
		if x >= b.from and x <= b.to and b.wears != "unseen" and absf(b.line[clampi(roundi(x) - b.from, 0, b.line.size() - 1)] - y) < 4.0:
			return ONTO
	return 0.0


## May a fish leap here? Open water, no deck over it, no heron near.
func open_water(x: float) -> bool:
	var water := _place.ground.water(x)
	if water >= WldGround.NOTHING or _place.ground.top(x) < water:
		return false
	for b: Dictionary in _place.ground.boards:
		if x > b.from - 40.0 and x < b.to + 40.0 and b.line[clampi(roundi(x) - b.from, 0, b.line.size() - 1)] > water - 260.0:
			return false
	return not lives.any(func(o: Dictionary) -> bool: return o.kind == "heron" and absf(o.at.x - x) < APART or o.kind == "duck" and absf(o.at.x - x) < 70.0)


## Where a frog can sit near x: on the ground, or at the rim of the water, not on a deck over it.
static func shore(ground: WldGround, x: float) -> Vector2:
	for d in range(0, 900, 8):
		for at: float in [x + d, x - d]:
			if at > 20.0 and at < ground.level.wide - 20.0 and float(ground.top(at)) <= ground.water(at) and ground.top(at) == ground.way(at):
				return Vector2(at, ground.top(at))
	return Vector2(x, ground.way(x))


## What it comes down on: the way itself, not a ledge over it.
func _foot(l: Dictionary) -> int:
	return _place.ground.way(l.at.x)


func paints_birds() -> bool:
	return _paint != null and _parts.has("bird")


func bad_weather() -> bool:
	return maxf(_place.wet, _place.snow) > 0.3 or maxf(float(WldPlace.WEATHERS[_place.weather].get("rain", 0.0)), float(WldPlace.WEATHERS[_place.weather].get("snow", 0.0))) >= 0.3


## The nearest one of the play: his place, or INF.
func _somebody(at: Vector2) -> Vector2:
	var best := Vector2(INF, INF)
	for a in ActWorld.actors:
		if a.is_visible_in_tree() and a.position.distance_squared_to(at) < best.distance_squared_to(at):
			best = a.position
	return best


func step() -> void:
	if _paint == null or lives.is_empty() and _place.life.birds.is_empty():
		return
	var tempo := 0.6 if _place.calm else 1.0
	for l in lives:
		if absf(l.at.x - _place.corner.x - WldPlace.VIEW.x * 0.5) > 1900.0:
			continue
		l.beat += tempo / 60.0
		l.wait -= 1
		var who := _somebody(l.at)
		match l.kind:
			"cat", "cat_lies":
				if absf(who.x - l.at.x) < 700.0 and absf(who.x - l.at.x) > 60.0:              # it looks after whoever goes by
					l.way = move_toward(l.way, signf(who.x - l.at.x), 0.12)
			"duck": _duck(l, who)
			"frog", "mouse": _shy(l, who)
			"dragonfly": _darts(l)
			"butterfly", "moth": _flutters(l)
			"fish": _leaps(l)
			"hen":
				if absf(who.x - l.at.x) < OFF and absf(who.y - l.at.y) < 160.0 and l.wait < 60:     # out of the way of feet
					l.wait = 100
					l.vel.x = 2.2 * signf(l.at.x - who.x)
				elif l.wait <= 0:
					l.wait = _rng.randi_range(70, 240)
					l.vel.x = [0.0, 0.0, 0.8, -0.8][_rng.randi_range(0, 3)]
					if absf(l.at.x - l.home.x) > 110.0:
						l.vel.x = 0.8 * signf(l.home.x - l.at.x)
				_walks(l)
			"snail":
				l.vel.x = 0.055 * signf(l.way) if absf(l.at.x - l.home.x) < 90.0 or signf(l.home.x - l.at.x) == signf(l.way) else -0.055 * signf(l.way)
				_walks(l)
	queue_redraw()
	_lines.queue_redraw()


func _walks(l: Dictionary) -> void:
	l.at.x += l.vel.x
	if l.vel.x != 0.0:
		l.way = signf(l.vel.x)
	var y := _foot(l) if l.kind in LOW else _place.ground.stands(l.at.x, l.home.y - 40.0)
	if y < WldGround.NOTHING and absf(y - l.at.y) < 40.0:
		l.at.y = y
	elif l.kind != "snail":
		l.at.x -= l.vel.x


func _duck(l: Dictionary, who: Vector2) -> void:
	if l.wait <= 0:
		l.wait = _rng.randi_range(160, 420)
		l.to = l.home + Vector2(_rng.randf_range(-230, 230), 0)
	var fear := absf(who.x - l.at.x) < 150.0 and absf(who.y - l.at.y) < 200.0
	if fear:
		l.to = l.at + Vector2(200.0 * signf(l.at.x - who.x), 0)
	var to: float = clampf((l.to.x - l.at.x) * 0.01, -1.0, 1.0) * (1.5 if fear else 0.55)
	if _place.ground.water(l.at.x + signf(to) * 70.0) >= WldGround.NOTHING:
		to = 0.0
	l.vel.x = lerpf(l.vel.x, to, 0.03)
	l.at.x += l.vel.x
	if absf(l.vel.x) > 0.12:
		l.way = move_toward(l.way, signf(l.vel.x), 0.08)
	l.at.y = l.home.y + 7.0 + sin(l.beat * 1.7) * 2.0
	if Engine.get_physics_frames() % 90 == int(l.born) * 11 % 90 and absf(l.vel.x) > 0.2:
		_place.life.ring(l.at, 0.14)


## Frogs and mice: they sit; when somebody comes they are gone, and after a while they dare to come back.
func _shy(l: Dictionary, who: Vector2) -> void:
	match l.state:
		"rests":
			if who.distance_to(l.at) < NEAR:
				l.state = "goes"
				l.way = 1.0 if l.at.x > who.x else -1.0
				l.vel = Vector2(l.way * 5.5, -8.5) if l.kind == "frog" else Vector2(l.way * 7.0, 0)
				l.wait = 80
		"goes":
			l.at += l.vel
			if l.kind == "frog":
				l.vel.y += 0.5
				var water := _place.ground.water(l.at.x)
				if l.vel.y > 0.0 and l.at.y > water and water < _place.ground.top(l.at.x):
					_place.life.splash(Vector2(l.at.x, water), 0.35)
					l.state = "away"
				elif l.vel.y > 0.0 and l.at.y > _foot(l):
					l.at.y = _foot(l)
					l.vel = Vector2(l.way * 5.5, -8.0)
					if l.wait < 0:
						l.state = "away"
			else:
				l.at.y = _foot(l)
				if l.wait < 0:
					l.state = "away"
			if l.state == "away":
				l.wait = 420
		"away":
			if l.wait < 0 and who.distance_to(l.home) > NEAR * 2.2:
				l.state = "rests"
				l.at = l.home
				l.vel = Vector2.ZERO


func _darts(l: Dictionary) -> void:
	if l.wait <= 0:
		l.wait = _rng.randi_range(26, 150)
		l.to = l.home + Vector2(_rng.randf_range(-210, 210), 0)
		l.to.y = _place.ground.way(l.to.x) - _rng.randf_range(60, 90)
	var pull: Vector2 = (l.to - l.at) * 0.020
	l.vel = (l.vel + pull.limit_length(1.1)) * 0.86
	l.at += l.vel
	l.at.y = minf(l.at.y, _place.ground.way(l.at.x) - 52.0)
	if absf(l.vel.x) > 0.6:
		l.way = signf(l.vel.x)
	l.turn = lerpf(l.turn, clampf(l.vel.y * 0.05, -0.4, 0.4), 0.1)


func _flutters(l: Dictionary) -> void:
	if l.kind == "moth" and l.wait <= 0:                      # to the nearest light that burns; when none does, it does not know where to go
		l.wait = 50
		var best := INF
		l.to = l.home + Vector2(_rng.randf_range(-160, 160), _rng.randf_range(-120, 60))
		for light in _place.lights.list:
			if light.on and light.kind == "lamp" and light.at.distance_to(l.at) < minf(best, 700.0):
				best = light.at.distance_to(l.at)
				l.to = light.at
	elif l.kind == "butterfly" and l.wait <= 0:
		l.wait = _rng.randi_range(60, 200)
		l.to = l.home + Vector2(_rng.randf_range(-260, 260), _rng.randf_range(-110, 70))
	var round_ := Vector2(cos(l.beat * 2.3 + l.born), sin(l.beat * 3.1 + l.born * 2.0) * 0.8) * (62.0 if l.kind == "moth" else 40.0)
	l.vel = (l.vel + ((l.to + round_ - l.at) * 0.010).limit_length(0.30)) * 0.94
	for a in ActWorld.actors:                                 # never across a face
		var off: Vector2 = l.at - (a.position - Vector2(0, a.size.y * 0.55))
		var room := OFF + a.size.y * 0.45
		if a.is_visible_in_tree() and off.length() < room:
			l.vel += off.normalized() * 0.55 * (1.0 - off.length() / room) + Vector2(0, -0.10)
	l.at += l.vel + Vector2(0, sin(l.beat * 13.0) * 1.1)


func _leaps(l: Dictionary) -> void:
	if l.state == "rests" and l.wait <= 0:
		l.wait = 60
		var x: float = l.home.x + _rng.randf_range(-260, 260)
		l.way = 1.0 if _rng.randf() < 0.5 else -1.0
		l.vel = Vector2(l.way * _rng.randf_range(1.8, 3.0), -sqrt(2.0 * 0.34 * (20.0 + LEAP * _rng.randf_range(0.55, 0.95))))
		if not open_water(x) or not open_water(x + l.vel.x * 42.0):
			return
		l.state = "goes"
		l.at = Vector2(x, l.home.y + 20.0)
		_place.life.splash(Vector2(l.at.x, l.home.y), 0.4)
	elif l.state == "goes":
		l.at += l.vel
		l.vel.y += 0.34
		l.turn = l.vel.angle() if l.way > 0.0 else PI - l.vel.angle()
		if l.vel.y > 0.0 and l.at.y > l.home.y + 16.0:
			_place.life.splash(Vector2(l.at.x, l.home.y), 0.55)
			l.state = "rests"
			l.wait = _rng.randi_range(260, 700)


# --- drawing ------------------------------------------------------------------------------------------------------------------------------

func _part(what: String, at: Vector2, size: Vector2, angle: float = 0.0, cover: float = 1.0) -> void:
	if not _parts.has(what):
		return
	var b: Array = _parts[what]
	WldStrings.quad(_v, _uv, _c, _i, Transform2D(angle, Vector2.ZERO) * Transform2D(Vector2(size.x, 0), Vector2(0, size.y), Vector2.ZERO), Rect2(b[0], b[1], b[2], b[3]), Vector2(b[4], b[5]), _page, Color(0, 0, 0.5, cover))
	for k in range(_v.size() - 4, _v.size()):
		_v[k] += at


func _draw() -> void:
	if _paint == null:
		return
	_v = PackedVector2Array()
	_uv = PackedVector2Array()
	_c = PackedColorArray()
	_i = PackedInt32Array()
	var night := float(_place.now.get("moon", 0.0)) > 0.5
	var bad := bad_weather()
	for l in lives:
		if absf(l.at.x - _place.corner.x - WldPlace.VIEW.x * 0.5) > 1300.0:
			continue
		var k: float = SIZE[l.kind]
		var way: float = l.way
		var turned := Vector2(k * (way if absf(way) > 0.15 else 0.15), k)
		match l.kind:
			"cat", "cat_lies":
				var on: Vector3 = l.dry if bad else l.sits
				l.at = Vector2(on.x, on.y - on_planks(on.x, on.y))
				_tail(l, k, on.z)
				_part(l.kind, l.at, turned * Vector2(1.0, 1.0 + 0.018 * sin(l.beat * 2.2)), on.z)
			"dragonfly":
				if not night and not bad:
					var s := signf(way)
					for w: Array in [[-1.05, 0.75], [-0.70, 0.9], [-2.25, 0.8], [-1.85, 0.7]]:
						var a: float = w[0] + 0.32 * sin(l.beat * 70.0 + w[1] * 9.0)
						_part("dragon_wing", l.at + Vector2(-6.0 * s, -2) * k, Vector2(k * w[1], k * w[1]), a, 0.55)
					_part("dragonfly", l.at, Vector2(k * s, k), l.turn * s)
			"butterfly", "moth":
				if night == (l.kind == "moth") and not bad:
					var open_ := 0.25 + 0.75 * absf(sin(l.beat * 11.0))
					var lean: float = clampf(l.vel.x * 0.16, -0.5, 0.5)
					_part(l.wing, l.at, Vector2(k * open_, k), lean)
					_part(l.wing, l.at, Vector2(-k * open_, k), lean)
			"fish":
				if l.state == "goes":
					_part("fish", l.at, Vector2(k * signf(way), k), l.turn * signf(way) if way > 0.0 else -l.turn)
			"frog", "mouse":
				if l.state != "away":
					var puff := 1.0 + (0.05 * sin(l.beat * 5.0) if l.state == "rests" else 0.22 * clampf(-l.vel.y / 8.0, -0.6, 1.0) if l.kind == "frog" else 0.0)
					_part(l.kind, l.at, Vector2(turned.x / puff, turned.y * puff))
			"kite":
				if night or bad:
					continue
				_part("kite", l.at + _kite(l), Vector2.ONE * k, 0.35 + 0.22 * sin(l.beat * 0.9))
			"hen":
				var pecks: float = maxf(0.0, sin(l.beat * 6.0)) * 0.55 if fmod(l.beat, 4.0) < 1.5 and l.vel.x == 0.0 else 0.0
				_part("hen", l.at - Vector2(0, on_planks(l.at.x, l.at.y)), turned, pecks * signf(way))
			_:
				_part(l.kind, l.at + Vector2(0, 0), turned, 0.02 * sin(l.beat * 1.2))
	if paints_birds():
		for b: Array in _place.life.birds:
			_bird(b)
	if not _i.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _i, _v, _c, _uv, PackedInt32Array(), PackedFloat32Array(), _paint.get_rid())


func _bird(b: Array) -> void:
	var at: Vector2 = b[0]
	if absf(at.x - _place.corner.x - WldPlace.VIEW.x * 0.5) > 1300.0:
		return
	var k: float = SIZE.bird
	var s: float = b[4]
	if b[3]:
		var beat := sin(b[2] * 2.0)
		var lean := clampf(b[1].y * 0.05, -0.4, 0.2) * s
		_part("bird_wing", at + Vector2(3.0 * s, -21.0), Vector2(k * 0.85 * s, k * 0.8 * (beat * 0.9 + 0.1)), lean + 0.25 * s)
		_part("bird", at, Vector2(k * s, k), lean)
		_part("bird_wing", at + Vector2(0, -20.0), Vector2(k * s, k * (beat * 1.1 + 0.15)), lean + 0.1 * s)
	else:
		var pecks := maxf(0.0, sin(b[2])) * 0.42 if fmod(b[2], 9.0) > 4.5 else 0.0
		_part("bird", at + Vector2(0, 2.0 - on_planks(at.x, at.y + 2.0)), Vector2(k * s, k), pecks * s)


## One tail in one curve: it begins inside the body, and it never lies quite still. Its soft edges come from the picture.
func _tail(l: Dictionary, k: float, lean: float) -> void:
	var b: Array = _parts.get("cat_tail", [])
	if b.is_empty():
		return
	var lies: bool = l.kind == "cat_lies"
	var way_ := signf(l.way) if l.way != 0.0 else 1.0
	var at: Vector2 = Vector2((-22.0 if lies else -10.0) * way_, -12.0 if lies else -9.0) * k
	var a := 0.10 if lies else 0.30
	var n := _v.size()
	for j in 13:
		var u := j / 12.0
		var way := Vector2(-way_ * cos(a), sin(a))
		var aside := Vector2(-way.y, way.x) * 7.5 * k * (1.0 if way.x > 0.0 else -1.0)
		if not lies or at.y > -6.0 * k:
			at.y = minf(at.y, -5.0 * k)                                       # it lies on the floor, not in it
		for s: float in [-1.0, 1.0]:
			_v.append(l.at + (at + aside * s).rotated(lean))
			_uv.append(Vector2(b[0] + 10.0 + 105.0 * u, b[1] + 64.0 + 11.0 * s) / _page)
			_c.append(Color(0, 0, 0.5, 1))
		if j > 0:
			for w: int in [0, 1, 3, 0, 3, 2]:
				_i.append(n + (j - 1) * 2 + w)
		at += way * 5.6 * k
		a -= 0.30 * smoothstep(0.30, 1.0, u) + 0.07 * sin(l.beat * 1.6 - u * 4.0) * u


func _kite(l: Dictionary) -> Vector2:
	return Vector2(26.0 * sin(l.beat * 0.55) + 14.0 * sin(l.beat * 1.3), 18.0 * sin(l.beat * 0.8 + 1.0) - _place.blows() * 26.0)


func _draw_lines() -> void:
	if float(_place.now.get("moon", 0.0)) > 0.5 or bad_weather():
		return
	for l in lives:
		if l.kind != "kite" or absf(l.at.x - _place.corner.x - WldPlace.VIEW.x * 0.5) > 1700.0:
			continue
		var at: Vector2 = l.at + _kite(l)
		var foot := Vector2(l.at.x - 420.0, _place.ground.stands(l.at.x - 420.0, -WldGround.NOTHING) - 30.0)
		var line := PackedVector2Array()
		for k in 17:
			line.append(foot.lerp(at, k / 16.0) + Vector2(0, 60.0 * 4.0 * (k / 16.0) * (1.0 - k / 16.0)))
		_lines.draw_polyline(line, Color(Color(_place.now.shade) * 0.6, 0.75), 1.6, true)
		var tail := PackedVector2Array()
		for k in 12:
			tail.append(at + Vector2(-10.0 - k * 9.0, 44.0 + k * 11.0) + Vector2(1, -0.7) * 9.0 * sin(l.beat * 3.0 - k * 0.8) * (k / 11.0))
		_lines.draw_polyline(tail, Color(_place.now.shade) * Color("b06a4a"), 2.2, true)
		for k: int in [3, 6, 9, 11]:
			var c: Color = Color(_place.now.key) * [Color("d9553f"), Color("eab04a")][k % 2]
			_lines.draw_colored_polygon(PackedVector2Array([tail[k], tail[k] + Vector2(-9, -6), tail[k] + Vector2(-9, 5)]), c)
			_lines.draw_colored_polygon(PackedVector2Array([tail[k], tail[k] + Vector2(9, -5), tail[k] + Vector2(9, 6)]), c)

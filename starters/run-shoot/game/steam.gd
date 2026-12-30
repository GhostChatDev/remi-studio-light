class_name GameSteam
extends Node2D
## Everything wet, hot and bright on the roof, drawn by code in whole px: rain and its rings, steam, the light at the muzzle, shots, and their glow on
## the wet slates. It only looks at the game and never changes a rule. LESS MOTION in the menu: half the rain, no trembling.

const RAIN: int = 54                   # drops in the picture at once
const MOST: int = 140                  # clouds of steam

var room: Node2D                       # the GameRoof
var clouds: Array[Dictionary] = []     # {at, v, r, age, life, hot}
var flashes: Array[Dictionary] = []    # {at, way, big, age}
var rings: Array[Vector3] = []         # x, y, age: where a drop fell
var bar := Node2D.new()                # the health of the big one
var _air: Array[Dictionary] = []       # shots that flew a step ago: one that ended in a wall hisses
var _dice := RandomNumberGenerator.new()      # for the eye only
var _tops: PackedInt32Array = []       # y of the uppermost roof in every column
var _clock: int = 0


func _init(of: Node2D) -> void:
	room = of
	z_index = 22                       # over the shots
	process_physics_priority = 101    # after the camera
	bar.z_index = 70
	bar.draw.connect(_draw_boss)
	add_child(bar)
	var m: ActMap = room.map
	for x in m.cols:
		var top := m.rows * m.tile + 200
		for y in m.rows:
			if m.kind(x, y) in [ActMap.SOLID, ActMap.ONE_WAY]:
				top = y * m.tile
				break
		_tops.append(top)


func top_at(x: float) -> int:
	return _tops[clampi(int(x) / room.map.tile, 0, _tops.size() - 1)]


func puffs(at: Vector2, many: int, wild: float = 1.0) -> void:
	for i in many:
		cloud(at + Vector2(_dice.randf_range(-6, 6), _dice.randf_range(-6, 6)) * wild, Vector2(_dice.randf_range(-1.0, 1.0), _dice.randf_range(-1.6, -0.2)) * wild, _dice.randf_range(3, 7) + wild * 1.5, _dice.randi_range(24, 50))


func cloud(at: Vector2, v: Vector2, r: float, life: int, hot: bool = false) -> void:
	if clouds.size() < MOST:
		clouds.append({"at": at, "v": v, "r": r, "age": 0, "life": life, "hot": hot})


func flash(at: Vector2, way: Vector2, big: bool) -> void:
	flashes.append({"at": at, "way": way, "big": big, "age": 0})
	for i in 7 if big else 2:
		cloud(at + way * 6.0, way * _dice.randf_range(0.6, 3.0) + Vector2(_dice.randf_range(-0.7, 0.7), _dice.randf_range(-0.9, 0.2)), 4.0 if big else 2.0, _dice.randi_range(14, 26))


func _physics_process(_delta: float) -> void:
	_clock += 1
	queue_redraw()
	bar.queue_redraw()
	if not ActStep.running():
		return
	for f in flashes:
		f.age += 1
	flashes = flashes.filter(func(f: Dictionary) -> bool: return f.age < (9 if f.big else 5))
	for c in clouds:
		c.age += 1
		c.at += c.v
		c.v = c.v * 0.94 + Vector2(0.02, -0.03)
	clouds = clouds.filter(func(c: Dictionary) -> bool: return c.age < c.life)
	for i in rings.size():
		rings[i].z += 1.0
	rings = rings.filter(func(r: Vector3) -> bool: return r.z < 10.0)
	_hiss()
	_boil()
	var view := ActWorld.view()
	for i in 1 if ActJuice.calm else 2:
		var x := _dice.randf_range(view.position.x, view.end.x)
		if top_at(x) < view.end.y:
			rings.append(Vector3(roundf(x), top_at(x), 0))


## A shot that ends on wet stone: sparks, and it hisses.
func _hiss() -> void:
	for s in _air:
		if s.life <= 0 and s.age < ActShots.LIFE and ActWorld.solid(Rect2i(Vector2i(s.at) - Vector2i.ONE * (int(s.size) / 2 + 3), Vector2i.ONE * (int(s.size) + 6))):
			var warm: bool = s.team == ActBox.FOE
			for i in 2 if s.size < 12 else 5:
				cloud(s.at, Vector2(-signf(s.v.x) * _dice.randf_range(0.0, 1.0), _dice.randf_range(-1.4, -0.4)), 2.0 + s.size * 0.12, _dice.randi_range(16, 32))
			ActJuice.burst(s.at, 5 if warm else 3, GameKitchen.DANGER.body if warm else Color("#" + GameData.FEEL.blade[3]))
			SndLayers.play("hiss", {"weight": 1}, s.at, GameKitchen.SOUND)
	_air = ActShots.current.list.duplicate() if ActShots.current != null else ([] as Array[Dictionary])


## What boils steams: from lids and chimneys, more before a blow, and the big one all the time.
func _boil() -> void:
	for f: Variant in room.foes:
		if is_instance_valid(f) and f.st in ["warn", "attack"] and _clock % 4 == 0:
			cloud(f.position + Vector2(-f.facing * 6.0, -f.size.y - 2.0), Vector2(_dice.randf_range(-0.4, 0.4), -1.5), 3.0, 22)
	var b: Variant = room.boss
	if is_instance_valid(b) and b.awake() and _clock % (3 if b.phase > 0 or b.st in ["warn", "change", "dead"] else 9) == 0:
		cloud(b.position + Vector2(_dice.randf_range(-6, 6) - b.facing * 2.0, -b.size.y - 24.0), Vector2(_dice.randf_range(-0.5, 0.5), -1.8), 5.0 + b.phase * 1.5, 40)
		if b.phase > 0:
			cloud(b.position + Vector2(-b.facing * 48.0, -b.size.y + 2.0), Vector2(-b.facing * 0.6, -1.6), 4.0, 30)
	var a: Rect2i = room.arena
	if a.has_area() and _clock % 3 == 0:                                   # the steam that shuts the way
		for x: int in [a.position.x, a.end.x]:
			if x > 0 and x < int(room.map.area().end.x) and top_at(x) < a.end.y:
				cloud(Vector2(x + _dice.randf_range(-5, 5), top_at(x)), Vector2(_dice.randf_range(-0.25, 0.25), -4.6), 6.0, 46)


# --- painting ---------------------------------------------------------------------------------------------------------------------

func _disc(c: CanvasItem, middle: Vector2, r: float, colour: Color, grain: float = 2.0) -> void:
	var y := -ceilf(r / grain) * grain
	while y < r:
		var half := roundf(sqrt(maxf(r * r - (y + grain * 0.5) * (y + grain * 0.5), 0.0)) / grain) * grain
		if half > 0.0:
			c.draw_rect(Rect2((middle + Vector2(-half, y)).round(), Vector2(half * 2.0, grain)), colour)
		y += grain


## Called by ActShots for every shot. His: a long flat bolt, white where it is hot. Theirs: a small star with points that turn, pink with a dark rim: whoever
## sees a star jumps or ducks, whoever sees something round and golden takes it.
func paint_shot(c: ActShots, s: Dictionary) -> void:
	var at: Vector2 = s.at.round()
	var way: Vector2 = s.v.normalized()
	var r: float = s.size * 0.5
	if s.team == ActBox.HERO:
		if s.age < 2:
			return                         # still in the light of the muzzle
		var own: Array = GameData.FEEL.blade
		var big: bool = s.size > 12
		var long := 7 if big else 6
		for part: Array in [[1.0, own[0], own[1]], [0.0, own[2], own[3]]]:      # first all of the rim, then all of the light
			for i in range(long, -1, -1):
				var w := r * (1.0 - i * (0.12 if big else 0.13))
				_disc(c, at - way * i * (6.0 if big else 5.0), w + part[0], Color("#" + part[1 if i > long / 2 else 2]))
		for i in range(long / 2, -1, -1):
			_disc(c, at - way * i * 5.0, r * (0.66 - i * 0.1), Color.WHITE)
		return
	var hot: Dictionary = GameKitchen.DANGER
	if s.clip == "wave":
		var beat: int = s.age / 3 % 2
		for i in 5:
			var tall: float = s.size * [0.5, 0.85, 1.3, 0.9, 0.45][i] + (3.0 if (i + beat) % 2 == 0 else 0.0)
			var x: float = at.x - signf(way.x) * (i - 1) * 6.0 - 3.0
			c.draw_rect(Rect2(x, at.y + r - tall, 7, tall), hot.rim)
			c.draw_rect(Rect2(x + 1, at.y + r - tall + 2, 5, tall - 2), hot.tail if i > 2 else hot.body)
			c.draw_rect(Rect2(x + 2, at.y + r - tall * 0.5, 3, tall * 0.5), hot.heart if i < 3 else hot.body)
		return
	if s.clip == "spit":                   # out of the spout, and up to its height
		at.y += roundf(10.0 * maxf(1.0 - s.age / 9.0, 0.0))
	for i in range(3, 0, -1):              # what it loses on its way
		_star(c, at - way * i * (r + 1.0), r * (0.62 - i * 0.12), s.age / 3 + i, hot.tail)
	_star(c, at, r + 1.0, s.age / 3, hot.rim)
	_star(c, at, r, s.age / 3, hot.body)
	_disc(c, at, maxf(r * 0.45, 2.0), hot.heart)


## Four points and a body, out of whole px. Every other time the points stand askew.
func _star(c: CanvasItem, at: Vector2, r: float, turn: int, colour: Color) -> void:
	_disc(c, at, r * 0.8, colour)
	var long := roundf(r + 2.0)
	if turn % 2 == 0 or ActJuice.calm:
		c.draw_rect(Rect2(at - Vector2(long, 1), Vector2(long * 2.0, 2)), colour)
		c.draw_rect(Rect2(at - Vector2(1, long), Vector2(2, long * 2.0)), colour)
		c.draw_rect(Rect2(at - Vector2(long - 2.0, 2), Vector2(long * 2.0 - 4.0, 4)), colour)
		c.draw_rect(Rect2(at - Vector2(2, long - 2.0), Vector2(4, long * 2.0 - 4.0)), colour)
	else:
		for i: float in [r * 0.5, r * 0.8]:
			for x: float in [-i, i]:
				for y: float in [-i, i]:
					c.draw_rect(Rect2((at + Vector2(x, y)).round() - Vector2(2, 2), Vector2(4, 4)), colour)


func _draw() -> void:
	var view := ActWorld.view()
	_draw_glow(view)
	for c in clouds:
		var k: float = float(c.age) / c.life
		var r: float = c.r * (0.7 + 1.5 * k)
		_disc(self, c.at, r, Color(room.place.colour(7 if k < 0.4 else 6), 0.42 * (1.0 - k)))
		_disc(self, c.at - Vector2(r * 0.2, r * 0.3), r * 0.6, Color(room.place.colour(9), 0.30 * (1.0 - k)))
	_draw_gathering()
	for f in flashes:
		_draw_flash(f)
	_draw_rain(view)


## Whatever is hot or bright shines on the wet roof under it.
func _draw_glow(view: Rect2i) -> void:
	var spots: Array = []                  # x, y, half as wide, colour
	for s in ActShots.current.list if ActShots.current != null else []:
		spots.append([s.at, s.size * 1.3, GameKitchen.DANGER.body if s.team == ActBox.FOE else Color("#" + GameData.FEEL.blade[2])])
	for f in flashes:
		spots.append([f.at, 60.0 if f.big else 26.0, Color("#" + GameData.FEEL.blade[3])])
	for f: Variant in room.foes:
		if is_instance_valid(f) and f.st == "warn":
			spots.append([f.position - Vector2(0, 10), 12.0 + 16.0 * f.state().t, GameKitchen.DANGER.body])
	for spot: Array in spots:
		var top := top_at(spot[0].x)
		var far: float = top - spot[0].y
		if far > -6.0 and far < 130.0 and top < view.end.y:
			var strength := 0.5 * (1.0 - far / 130.0)
			for i in 3:
				var half: float = roundf(spot[1] * (1.0 - i * 0.28))
				draw_rect(Rect2(roundf(spot[0].x) - half, top + i * 3, half * 2.0, 2), Color(spot[2], strength * (1.0 - i * 0.25)))


## Light runs together at the tip while he holds the button, and trembles when it is full.
func _draw_gathering() -> void:
	var hero: GameGunner = room.hero
	var k := hero.gathers()
	if k <= 0.0 or hero.st == "dead":
		return
	var at := hero.tip()
	var cold: Array = GameData.FEEL.blade
	var full := k >= 1.0
	for i in 6:
		var life := fmod(_clock * 0.05 + i / 6.0, 1.0)
		var from := Vector2.from_angle(i * 2.4 + floorf(_clock * 0.05 + i / 6.0) * 1.7) * (30.0 * (1.0 - life))
		draw_rect(Rect2((at + from).round() - Vector2.ONE, Vector2(2, 2) if life < 0.6 else Vector2(3, 3)), Color("#" + cold[2 if life < 0.5 else 3]))
	var r := 2.0 + 7.0 * k + (1.5 if full and _clock / 3 % 2 == 0 and not ActJuice.calm else 0.0)
	_disc(self, at, r + 2.0, Color("#" + cold[1]))
	_disc(self, at, r, Color("#" + cold[3]))
	_disc(self, at, r * 0.55, Color.WHITE)
	if full:
		var out := fmod(_clock * 0.06, 1.0)
		draw_arc(at, 8.0 + out * 16.0, 0, TAU, 16, Color(Color("#" + cold[3]), 0.8 * (1.0 - out)), 2.0)


## A star for two steps, then a ring that opens.
func _draw_flash(f: Dictionary) -> void:
	var cold: Array = GameData.FEEL.blade
	var size: float = (30.0 if f.big else 13.0) * (1.0 - f.age / (11.0 if f.big else 6.0))
	var way: Vector2 = f.way
	var side := way.orthogonal()
	if f.age < 3:
		_disc(self, f.at, size * 1.5, Color(Color("#" + cold[2]), 0.30), 4.0)
	for part: Array in [[1.0, cold[2]], [0.62, "ffffff"]]:
		var s: float = size * part[0]
		draw_colored_polygon([f.at + way * s * 1.7, f.at + side * s * 0.45, f.at - way * s * 0.5, f.at - side * s * 0.45], Color("#" + part[1]))
		draw_colored_polygon([f.at + (way + side).normalized() * s, f.at + way * s * 0.3, f.at + (way - side).normalized() * s, f.at - way * s * 0.2], Color("#" + part[1]))
	if f.big:
		draw_arc(f.at + way * 6.0, 8.0 + f.age * 5.0, way.angle() - 1.3, way.angle() + 1.3, 12, Color(Color("#" + cold[3]), 1.0 - f.age / 9.0), 3.0)


func _draw_rain(view: Rect2i) -> void:
	var many := RAIN / 2 if ActJuice.calm else RAIN
	var size := Vector2(view.size) + Vector2(60, 40)
	for i in many:
		var near := i % 3 == 0
		var speed := 11.0 if near else 7.5
		var x := fposmod(i * 137.5 - _clock * speed * 0.22 - view.position.x * (1.0 if near else 0.6), size.x)
		var y := fposmod(i * 71.3 + _clock * speed - view.position.y * (1.0 if near else 0.6), size.y)
		var at := (Vector2(view.position) + Vector2(x - 30.0, y - 20.0)).round()
		if at.y > top_at(at.x):
			continue
		var long := 11 if near else 7
		draw_line(at, at + Vector2(-long * 0.22, long), Color(room.place.colour(8 if near else 6), 0.55 if near else 0.36), 1.0)
	for r in rings:
		var half := 1.0 + floorf(r.z / 3.0) * 2.0
		draw_rect(Rect2(r.x - half, r.y - (2 if r.z < 4.0 else 0), 2, 1), Color(room.place.colour(8), 0.7 - r.z * 0.06))
		draw_rect(Rect2(r.x + half, r.y - (2 if r.z < 4.0 else 0), 2, 1), Color(room.place.colour(8), 0.7 - r.z * 0.06))


## Its name and its health, at the lower edge of the picture, before everything.
func _draw_boss() -> void:
	var view := ActWorld.view()
	var b: Variant = room.boss
	if not is_instance_valid(b) or b.shown <= 0.0:
		return
	var col := GameData.COLOURS
	var wide := floorf(view.size.x * 0.62)
	var at := Vector2(view.position.x + floorf((view.size.x - wide) * 0.5), view.end.y - 15)
	bar.draw_rect(Rect2(at - Vector2(2, 2), Vector2(wide + 4, 11)), Color(col.line, 0.9 * b.shown))
	bar.draw_rect(Rect2(at, Vector2(floorf(wide * b.part_left() * b.shown), 7)), col.health)
	bar.draw_rect(Rect2(at, Vector2(floorf(wide * b.part_left() * b.shown), 2)), col.goal)
	for part: Dictionary in GameKitchen.BOSS.phases.slice(1):
		bar.draw_rect(Rect2(at + Vector2(floorf(wide * part.from), 0), Vector2(1, 7)), col.line)
	ActText.write(bar, at + Vector2(2, -10), GameKitchen.BOSS.name, Color(col.ink, b.shown))

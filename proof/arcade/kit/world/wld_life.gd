class_name WldLife
extends Node2D
## What answers in a place: grass that parts where somebody walks and flies when a blow lands, rings in the water, shadows under feet, birds that fly up.
## The place makes it. A game can ask it too:  place.life.cut(rect)   place.life.ring(at)   place.life.push(at, 90.0, 1)

const CELL: int = 16                # px of the world for one px of the picture that the grass asks
const RINGS: int = 12
const BITS: int = 90                # blades in the air at most
const BACK: float = 0.10            # how fast a pushed tuft comes back, for each step
const GROWS: float = 0.0009         # and how fast a cut one grows again
const SHY: float = 330.0            # px at which birds fly up
const ROOM: float = 64.0            # px from bird to bird while they sit

var pushed: PackedFloat32Array = []
var speed: PackedFloat32Array = []
var fresh: PackedFloat32Array = []
var cuts: int = 0                   # tufts' cells that were cut, for tests
var rings: Array[Vector4] = []
var birds: Array = []               # [at, vel, beat, flown]
var _bits: Array = []               # [at, vel, turn, spin, length, colour, age]
var _busy: Dictionary = {}          # cells that move
var _image: Image
var _texture: ImageTexture
var _mats: Array[ShaderMaterial] = []
var _pools: Array[ShaderMaterial] = []
var _place: WldPlace
var _was: Dictionary = {}           # actor -> was in the water
var _shades: Node2D
var _colour: Color = Color("7d9a4e")
var _dark: Color = Color(0, 0, 0, 0.3)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _any: bool = false
var _soft: ImageTexture = soft_spot()


func begin(place: WldPlace, maker: WldMaker, of_seed: int) -> void:
	_place = place
	_rng.seed = of_seed
	z_as_relative = false
	z_index = 21
	var n := ceili(place.level.wide / float(CELL)) + 1
	pushed.resize(n)
	speed.resize(n)
	fresh.resize(n)
	fresh.fill(1.0)
	_image = Image.create_empty(n, 1, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0.5, 1.0, 0, 1))
	_texture = ImageTexture.create_from_image(_image)
	for m: ShaderMaterial in [maker.tufts, maker.tufts_front]:
		if m != null:
			m.set_shader_parameter("life", _texture)
			_mats.append(m)
	_pools = maker.pools
	for f: Dictionary in place.level.birds:
		var sits: Array[float] = []
		for i in f.count:
			var x: float = f.x
			for k in 40:                                      # each has its own spot: two birds in one place are one blot
				x = f.x + _rng.randf_range(-1, 1) * (70.0 + 38.0 * f.count + 4.0 * k)
				var flat := absf(place.ground.stands(x - 14.0, -WldGround.NOTHING) - place.ground.stands(x + 14.0, -WldGround.NOTHING)) < 16.0
				var cat := place.small != null and place.small.lives.any(func(l: Dictionary) -> bool: return String(l.kind).begins_with("cat") and absf(l.at.x - x) < ROOM * 1.3)
				if flat and not cat and place.ground.stands(x, -WldGround.NOTHING) < place.ground.water(x) and sits.all(func(o: float) -> bool: return absf(o - x) >= ROOM):
					break
			sits.append(x)
			birds.append([Vector2(x, place.ground.stands(x, -WldGround.NOTHING) - 2.0), Vector2.ZERO, _rng.randf() * 6.0, false, 1 if _rng.randf() < 0.5 else -1])
	_shades = Node2D.new()
	_shades.z_as_relative = false
	_shades.z_index = WldPlace.Z.shadows
	_shades.draw.connect(_draw_shades)
	add_child(_shades)
	place.add_child(self)
	place.ground.struck.connect(cut)


func lit(now: Dictionary) -> void:
	_colour = Color("8fa458") * Color(now.key).lerp(now.shade, 0.35)
	_colour.a = 1.0
	_dark = Color(Color(now.shade) * _place.tone * 0.20, 1.0)


## Somebody goes by: the grass leans away from him.
func push(at: Vector2, reach: float, way: float) -> void:
	var from := maxi(int((at.x - reach) / CELL), 0)
	var to := mini(int((at.x + reach) / CELL), pushed.size() - 1)
	for i in range(from, to + 1):
		var d := (i * CELL - at.x) / reach
		var much := (1.0 - d * d) * (signf(d) * 0.55 + way * 0.6)
		pushed[i] = move_toward(pushed[i], clampf(much, -1.0, 1.0), 0.22)
		speed[i] = 0.0
		_busy[i] = true


## A blow goes through here: what stands in it is cut, or at least blown aside.
func cut(r: Rect2i) -> void:
	for i in range(maxi(r.position.x / CELL, 0), mini(r.end.x / CELL, pushed.size() - 1) + 1):
		var y := _place.ground.top(i * CELL)
		if y == WldGround.NOTHING or r.end.y < y - 74 or r.position.y > y:
			continue
		speed[i] += (0.22 if i * CELL > r.get_center().x else -0.22)
		if fresh[i] > 0.4 and _place.ground.wears(i * CELL) in ["grass", "lush", "dry", "blue"]:
			fresh[i] = 0.0
			cuts += 1
			for k in 2:
				if _bits.size() < BITS:
					_bits.append([Vector2(i * CELL + _rng.randf_range(-8, 8), y - _rng.randf_range(12, 50)), Vector2(_rng.randf_range(-3, 3) + _place.blows() * 2.0, _rng.randf_range(-9, -3)), _rng.randf() * 6.0, _rng.randf_range(-0.3, 0.3), _rng.randf_range(12, 30), _rng.randf_range(0.75, 1.25), 0])
		_busy[i] = true


## A ring on the water. strength 1: a jump into it.
func ring(at: Vector2, strength: float = 0.5) -> void:
	rings.push_front(Vector4(at.x, at.y, 0.0, strength))
	if rings.size() > RINGS:
		rings.resize(RINGS)


func splash(at: Vector2, much: float) -> void:
	ring(at, much)
	for k in int(16 * much):
		if _bits.size() < BITS:
			_bits.append([at + Vector2(_rng.randf_range(-26, 26), -2), Vector2(_rng.randf_range(-4, 4), _rng.randf_range(-13, -4)) * (0.6 + much * 0.5), 0.0, 0.0, 0.0, 1.0, 0])


func step(place: WldPlace) -> void:
	for a in ActWorld.actors:
		_actor(a)
	_grass()
	if not _pools.is_empty():
		_water()
	for b: Array in _bits:
		b[0] += b[1]
		b[1].y += 0.42 if b[4] == 0.0 else 0.22
		b[1].x = lerpf(b[1].x, place.blows() * 3.0 if b[4] > 0.0 else b[1].x, 0.04)
		b[2] += b[3]
		b[6] += 1
	_bits = _bits.filter(func(b: Array) -> bool: return b[6] < 70)
	_birds()
	if _any or not _bits.is_empty() or not birds.is_empty():
		queue_redraw()
	_any = not _bits.is_empty()
	_shades.queue_redraw()


func _actor(a: ActBody) -> void:
	var wet: float = _place.ground.water(a.position.x)
	var inside := a.position.y > wet + 4.0
	if inside:
		var at := Vector2(a.position.x, wet)
		if not _was.get(a, false):
			splash(at, clampf(absf(a.vel.y) / 14.0, 0.35, 1.0))
		elif absf(a.vel.x) > 0.8 and Engine.get_physics_frames() % 14 == 0:
			splash(at + Vector2(a.facing * a.size.x * 0.4, 0), 0.32)
		elif Engine.get_physics_frames() % 75 == 0:
			ring(at, 0.18)
	if inside or _was.has(a):
		_was[a] = inside
	if not inside and a.position.y > _place.ground.top(a.position.x) - 60 and absf(a.vel.x) > 0.5:
		push(a.position, a.size.x * 0.8 + 22.0, signf(a.vel.x))


func _grass() -> void:
	if _busy.is_empty():
		return
	for i: int in _busy.keys():
		speed[i] = (speed[i] - pushed[i] * BACK) * 0.86
		pushed[i] = clampf(pushed[i] + speed[i], -1.0, 1.0)
		fresh[i] = minf(fresh[i] + GROWS, 1.0)
		if absf(pushed[i]) < 0.004 and absf(speed[i]) < 0.002 and fresh[i] >= 1.0:
			pushed[i] = 0.0
			_busy.erase(i)
		_image.set_pixel(i, 0, Color(pushed[i] * 0.5 + 0.5, fresh[i], 0, 1))
	_texture.update(_image)


func _water() -> void:
	for i in rings.size():
		rings[i].z += 0.016
	rings = rings.filter(func(r: Vector4) -> bool: return r.z < 1.0)
	var all := PackedVector4Array(rings)
	all.resize(RINGS)
	for m in _pools:
		m.set_shader_parameter("rings", all)
		m.set_shader_parameter("ring_count", rings.size())


func _birds() -> void:
	var scared := false
	for b: Array in birds:
		if b[3]:
			b[0] += b[1]
			b[1] += Vector2(b[4] * 0.05, -0.02 + 0.05 * sin(b[2] * 0.3))
			b[2] += 0.42
		else:
			b[2] += 0.05
			for a in ActWorld.actors:
				if absf(a.position.x - b[0].x) < (SHY if absf(a.vel.x) > 1.0 else 90.0) and absf(a.position.y - b[0].y) < 300:
					scared = true
					b[3] = true
					b[4] = 1 if a.position.x < b[0].x else -1
					b[1] = Vector2(b[4] * _rng.randf_range(4, 8), _rng.randf_range(-7, -4))
	if scared:                                            # one goes, all go
		for b: Array in birds:
			if not b[3] and birds.any(func(o: Array) -> bool: return o[3] and absf(o[0].x - b[0].x) < 420.0):
				b[3] = true
				b[1] = Vector2(b[4] * _rng.randf_range(3, 8), _rng.randf_range(-7, -4))
	birds = birds.filter(func(b: Array) -> bool: return b[0].y > -900.0)


func _draw() -> void:
	for b: Array in _bits:
		var fade := 1.0 - smoothstep(45.0, 70.0, b[6])
		if b[4] == 0.0:
			draw_circle(b[0], 3.2 * fade + 0.6, Color(Color(_place.now.haze).lerp(Color.WHITE, 0.55), 0.8 * fade))
		else:
			var way: Vector2 = Vector2.from_angle(b[2]) * b[4] * 0.5
			var aside: Vector2 = way.orthogonal().normalized() * 2.6
			draw_colored_polygon(PackedVector2Array([b[0] - way, b[0] + aside, b[0] + way, b[0] - aside]), Color(_colour * b[5], fade))
	if _place.small != null and _place.small.paints_birds():       # painted ones, with the cats and the ducks
		return
	var dark: Color = Color(_place.now.shade).darkened(0.62)
	var pale: Color = Color(_place.now.key).lerp(dark, 0.45)
	for b: Array in birds:
		_bird(b, dark, pale)


## A small marsh bird: body, breast in the light, beak, and wings while it flies.
func _bird(b: Array, dark: Color, pale: Color) -> void:
	var s: float = b[4]
	var at: Vector2 = b[0]
	var bob: float = 0.0 if b[3] else maxf(0.0, sin(b[2])) * 3.0
	var up := -11.0 if not b[3] else 0.0
	var on := func(x: float, y: float) -> Vector2: return at + Vector2(x * s, y + up)
	draw_colored_polygon(PackedVector2Array([on.call(-20, -4), on.call(-10, -9), on.call(2, -10), on.call(11, -5), on.call(9, 2), on.call(-1, 5), on.call(-11, 1)]), dark)
	draw_colored_polygon(PackedVector2Array([on.call(3, -2), on.call(11, -4), on.call(8, 3), on.call(-2, 4)]), pale)
	draw_circle(on.call(12, -10 + bob), 5.2, dark)
	draw_colored_polygon(PackedVector2Array([on.call(16, -12 + bob), on.call(24, -8.5 + bob), on.call(16, -8 + bob)]), Color("c08a45") * Color(_place.now.key))
	if b[3]:
		var w := sin(b[2] * 2.0)
		_wing(on.call(-6, -6), on.call(5, -7), on.call(-12, -10 - 30 * w), dark)
		_wing(on.call(-6, -6), on.call(-22, -7 - 36 * w), on.call(-12, -10 - 30 * w), dark)
		_wing(on.call(-5, -6), on.call(4, -7), on.call(-4, -9 - 21 * w), pale.lerp(dark, 0.5))
	else:
		draw_line(on.call(-1, 4), on.call(-2, 12), dark, 1.6)
		draw_line(on.call(3, 4), on.call(3, 12), dark, 1.6)


func _wing(a: Vector2, b: Vector2, c: Vector2, colour: Color) -> void:
	draw_primitive(PackedVector2Array([a, b, c]), PackedColorArray([colour, colour, colour]), PackedVector2Array())


## A soft shadow under everybody: a wide one, and a small dark one where the feet touch. It has the colour of the shade of this place and gets paler and smaller while he is in the air.
func _draw_shades() -> void:
	for a in ActWorld.actors:
		if not a.is_visible_in_tree():
			continue
		var y := _place.ground.stands(a.position.x, a.position.y - 6.0)
		if y >= WldGround.NOTHING or y > _place.ground.water(a.position.x):
			continue
		var far := clampf((y - a.position.y) / 420.0, 0.0, 1.0)
		var ends := floor_ends(_place.ground, a.position.x, y, a.size.x * 1.75 + 14.0)
		var lean := clampf(_place.ground.stands(minf(a.position.x + 16.0, ends.y), y - 40.0) - _place.ground.stands(maxf(a.position.x - 16.0, ends.x), y - 40.0), -32.0, 32.0) / 32.0
		var wide := a.size.x * lerpf(1.0, 0.62, far)
		_shades.draw_set_transform_matrix(Transform2D(Vector2(1, lean), Vector2(0, 1), Vector2(a.position.x, y + 6.0)))
		for one: Array in [[wide * 1.75, 25.0, 0.62, 12.0], [wide * 0.92, 11.0, 0.80, 3.0]]:
			var from: float = -one[3] * _place.lit_from - one[0]
			var left := maxf(from, ends.x - a.position.x)                   # it ends where the floor ends: no shadow lies on air
			var right := minf(from + one[0] * 2.0, ends.y - a.position.x)
			if right > left:
				var k: float = _soft.get_width() / (one[0] * 2.0)
				_shades.draw_texture_rect_region(_soft, Rect2(left, -one[1], right - left, one[1] * 2.0), Rect2((left - from) * k, 0, (right - left) * k, _soft.get_height()), Color(_dark, one[2] * pow(1.0 - far, 1.5)))
	_shades.draw_set_transform_matrix(Transform2D.IDENTITY)


## From where to where the floor at x, y goes on without a step, at most reach px each way.
static func floor_ends(ground: WldGround, x: float, y: float, reach: float) -> Vector2:
	var ends := Vector2(x, x)
	for way: float in [-1.0, 1.0]:
		var last := y
		var at := x
		while absf(at - x) < reach:
			var next := float(ground.stands(at + way * 4.0, last - 12.0))
			if absf(next - last) > 12.0:
				break
			at += way * 4.0
			last = next
		if way < 0.0:
			ends.x = at
		else:
			ends.y = at
	return ends


## A round spot that fades to its rim, once for all shadows.
static func soft_spot() -> ImageTexture:
	var img := Image.create_empty(64, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 64:
			var r := Vector2((x - 31.5) / 31.5, (y - 15.5) / 15.5).length()
			img.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - r, 0.0, 1.0), 1.35)))
	return ImageTexture.create_from_image(img)

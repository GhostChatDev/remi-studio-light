class_name WldBits
extends Node2D
## All small painted things that fly: sparks of a blow, dust, blades of grass, splashes, ink, chips, leaves of beaten foes. One node, two sheets:
## `low` lies round the feet, before the figures; `this` lies over the fight. WldSigns makes it and lights it.
##   bits.strike(at, push, weight)   bits.puff(feet, way, much, "grass")   bits.splash(at, much)   bits.ink(at, push)   bits.leaves(feet, tall)
## Lengths are px of a hero of 240, times `tall`. What waits while a hit holds the time: all but the sparks.

class Bit:
	var kind: int = 0
	var at: Vector2
	var v: Vector2
	var turn: float = 0.0
	var spin: float = 0.0
	var long: float = 8.0
	var wide: float = 4.0
	var grows: float = 0.0             # part of its size added in each step, less and less
	var fall: float = 0.0              # px a step and step
	var drag: float = 0.96
	var blown: float = 0.0             # how much of the wind it takes
	var age: int = 0
	var all: int = 30
	var keeps: float = 0.55            # part of its life in which all its paint is there
	var colour: Color = Color.WHITE
	var own: int = 0
	var flat: bool = false             # it turns over in the air
	var along: bool = false            # it points where it flies
	var ground: float = INF            # y where it lies down
	var rests: bool = false

const MOST: int = 170
const SPARKS: Array[int] = [0, 3, 5, 8, 12]
const DABS: Array[int] = [0, 5, 7, 9, 12]
const STAR: Array[float] = [0.0, 38.0, 48.0, 62.0, 80.0]        # px, how long a dab of light is, by weight
const HOLDS: Array[int] = [0, 6, 8, 11, 14]                     # steps the contact is seen
const CHIPS: Array[int] = [0, 1, 3, 5, 8]
const LEAVES: int = 40
const LEAF_LIFE: int = 74
const HOT: Array[Color] = [Color("ffd98a"), Color("ff9d42"), Color("f2662c")]
## Unlit paint. ground -> dust, and how many blades or bits fly with it
const EARTH: Dictionary = {"stone": Color("b9aea0"), "wood": Color("c4a27a"), "metal": Color("b4b8bc"), "earth": Color("a98862"), "path": Color("bfa27a"), "sand": Color("e0c792"), "grass": Color("a99c78"), "snow": Color("f3f6fb")}
const GRASS: Array[Color] = [Color("7f9a48"), Color("a3b45a"), Color("5f7c3a"), Color("c2b566")]
const FALLEN: Array[Color] = [Color("c9772e"), Color("a24e2b"), Color("d9a441"), Color("8a7a5c"), Color("b8653a"), Color("6f6a62")]
const INK: Color = Color("2e3148")
const WATER: Color = Color("bfdbe2")
const STUFF: Dictionary = {"stone": [Color("a59a90"), Color("7d736e")], "wood": [Color("b98a58"), Color("7e5a3a")], "metal": [Color("b8c0c8"), Color("79828e")], "cloth": [Color("b9a58c"), Color("8c7a68")], "glass": [Color("bfe0e4"), Color("7fb0bc")],
	"magic": [Color("b7a4d8"), Color("7d6aa8")], "paper": [Color("f0e4c8"), Color("cfbf9c")], "ink": [INK, Color("454a6a")]}

var tall: float = 1.0
var lit: Callable = func(paint: Color, _at: Vector2) -> Color: return paint      # WldSigns: paint -> its colour in the light of that place
var wind: Callable = func(_x: float) -> float: return 0.0                       # px a step
var floor_at: Callable = func(_at: Vector2) -> float: return INF               # y of the ground under a point
var over: Array[Bit] = []
var under: Array[Bit] = []
var low: Node2D
var bows: Array[Dictionary] = []       # {"at", "way", "age", "colour", "line"}: guards that held
var _ink: WldInk = WldInk.new()
var _bow: Array[Dictionary] = []       # dark, paint
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()                 # only for the picture


func _init() -> void:
	z_as_relative = false
	z_index = 46
	material = WldInk.material()
	low = Node2D.new()
	low.z_as_relative = false
	low.z_index = 6                    # after the actors, before the grass that stands before them
	low.material = material
	low.draw.connect(func() -> void: _paint(under, low))
	add_child(low)


func count() -> int:
	return over.size() + under.size()


# --- what one can ask for ---------------------------------------------------------------------------------------------------------------------

## A blow lands: a soft light, dabs of hot paint along the blow, sparks. It is light, so it glows by night too; with calm it only stands there and dries.
func strike(at: Vector2, push: Vector2, weight: int) -> void:
	weight = clampi(weight, 1, 4)
	var calm := ActJuice.calm
	var way := push.angle() if push != Vector2.ZERO else 0.0
	var r: float = STAR[weight] * tall
	var glow := _new(WldInk.GLOW, at, Color(HOT[0], 0.30 if calm else 0.42), HOLDS[weight], over)
	glow.long = r * 1.5
	glow.wide = r * 1.5
	glow.keeps = 0.2
	for i in DABS[weight]:
		var a := way + TAU * i / DABS[weight] + _dice.randf_range(-0.28, 0.28)
		var near := absf(cos(a - way))                       # longest along the blow
		var long := r * lerpf(0.55, 1.5, near * near) * _dice.randf_range(0.55, 1.15)
		var b := _new(WldInk.SPARK, at + Vector2.from_angle(a) * (long * 0.42), HOT[_dice.randi() % 3], HOLDS[weight] + _dice.randi_range(-2, 3), over)
		b.turn = a + PI                                      # broad where it landed, a thin point outwards: a flick of the brush
		b.long = long * 0.55
		b.wide = r * _dice.randf_range(0.055, 0.115)
		b.v = Vector2.ZERO if calm else Vector2.from_angle(a) * long * 0.035
		b.drag = 0.8
		b.keeps = 0.35
	for i in SPARKS[weight] / (2 if calm else 1):
		var a := way + _dice.randf_range(-0.75, 0.75) + (PI if i % 5 == 4 else 0.0)
		var fast := _dice.randf_range(7.0, 19.0) * (0.7 + 0.15 * weight) * tall
		var b := _new(WldInk.SPARK, at + Vector2.from_angle(a) * r * 0.3, HOT[_dice.randi() % 3], _dice.randi_range(13, 20 + weight * 2), over)
		b.v = Vector2.from_angle(a) * fast
		b.along = true
		b.long = _dice.randf_range(9.0, 15.0) * tall
		b.wide = _dice.randf_range(1.7, 3.3) * tall
		b.fall = 0.32 * tall
		b.drag = 0.88


## Light of a companion's spark that bursts, or of a rising ring: dabs in its colour that run out. It is light too.
func burst(at: Vector2, far: float, colour: Color) -> void:
	var glow := _new(WldInk.GLOW, at, Color(colour, 0.40), 12, over)
	glow.long = far * 1.1
	glow.wide = far * 1.1
	glow.keeps = 0.2
	for i in 9:
		var a := TAU * i / 9.0 + _dice.randf_range(-0.15, 0.15)
		var b := _new(WldInk.SPARK, at + Vector2.from_angle(a) * far * 0.42, colour.lerp(HOT[0], 0.35), _dice.randi_range(12, 17), over)
		b.turn = a
		b.v = Vector2.from_angle(a) * far * (0.02 if ActJuice.calm else 0.075) * _dice.randf_range(0.8, 1.2)
		b.drag = 0.84
		b.long = far * _dice.randf_range(0.13, 0.22)
		b.wide = far * 0.045
		b.keeps = 0.4


## A guard held: a bow of paint that stands before it, as a hand draws a shield.
func bow(at: Vector2, way: float, colour: Color, line: Color) -> void:
	if _bow.is_empty():
		for kind: int in [WldInk.WASH, WldInk.BRUSH]:
			var s := WldInk.shape()
			for k: Array in [[1.0, 0.075, 0.0], [0.74, 0.032, 0.20]]:
				var line_ := PackedVector2Array()
				for i in 5:
					var a := lerpf(-1.05, 1.05, i / 4.0) * float(k[0])
					line_.append(Vector2(cos(a) - 0.72 - float(k[2]), sin(a)) * 0.62)
				WldInk.stroke(s, kind, line_, float(k[1]) + (0.05 if kind == WldInk.WASH else 0.0), Vector3(0.25, 1.0, 0.3), 1.0, 3)
			_bow.append(s)
	bows.append({"at": at, "way": way, "age": 0, "colour": colour, "line": line})


## Dust of the ground at some feet. way: where it goes, px a step at 240; much 0..1: from a step in a run to the hardest landing.
func puff(feet: Vector2, way: Vector2, much: float, ground: String = "earth") -> void:
	if ground in ["wet", "water"]:
		return splash(feet, much * 0.6)
	var paint: Color = EARTH.get(ground, EARTH.earth)
	var many := 1 + roundi(3.0 * much)
	if ActJuice.calm:
		many = ceili(many * 0.5)
	for i in many:
		var b := _new(WldInk.PUFF, feet + Vector2(_dice.randf_range(-9.0, 9.0), -8.0 - 9.0 * much) * tall, lit.call(paint, feet), _dice.randi_range(24, 34) + int(14 * much), under)
		b.v = (way * _dice.randf_range(0.5, 1.25) + Vector2(0, _dice.randf_range(-0.9, -0.1))) * tall
		b.long = _dice.randf_range(17.0, 25.0) * (0.75 + 1.2 * much) * tall
		b.wide = b.long * _dice.randf_range(0.62, 0.85)
		b.grows = 0.055
		b.drag = 0.90
		b.fall = -0.012 * tall
		b.blown = 0.4
		b.keeps = 0.18
		b.turn = _dice.randf_range(-0.4, 0.4)
	if ground == "grass":
		blades(feet, way, roundi(1.0 + 5.0 * much))


## Blades of grass that are torn off and come down in the wind.
func blades(at: Vector2, way: Vector2, many: int, up: float = 1.0) -> void:
	for i in (ceili(many * 0.5) if ActJuice.calm else many):
		var b := _new(WldInk.LEAF, at + Vector2(_dice.randf_range(-16, 16), _dice.randf_range(-14, -2)) * tall, lit.call(GRASS[_dice.randi() % 4], at), _dice.randi_range(38, 62), under)
		b.v = (way * _dice.randf_range(0.3, 0.9) + Vector2(_dice.randf_range(-1.6, 1.6), _dice.randf_range(-6.0, -2.4) * up)) * tall
		b.long = _dice.randf_range(8.0, 15.0) * tall
		b.wide = _dice.randf_range(1.8, 3.0) * tall
		b.fall = 0.19 * tall
		b.drag = 0.955
		b.blown = 1.0
		b.turn = _dice.randf_range(0.0, TAU)
		b.spin = _dice.randf_range(-0.24, 0.24)
		b.ground = floor_at.call(b.at)


## Something falls into water, or runs through it. The rings on the water belong to WldLife.
func splash(at: Vector2, much: float) -> void:
	var paint: Color = lit.call(WATER, at)
	for i in roundi((3.0 + 15.0 * much) * (0.6 if ActJuice.calm else 1.0)):
		var side := _dice.randf_range(-1.0, 1.0)
		var b := _new(WldInk.DROP, at + Vector2(side * 22.0 * (0.5 + much), -2.0) * tall, paint, 60, under)
		b.v = Vector2(side * _dice.randf_range(1.5, 5.0), -_dice.randf_range(4.0, 13.5) * (0.45 + 0.65 * much)) * tall
		b.along = true
		b.long = _dice.randf_range(5.0, 9.5) * (0.7 + 0.5 * much) * tall
		b.wide = b.long * 0.55
		b.fall = 0.44 * tall
		b.drag = 0.99
		b.keeps = 0.9
		b.ground = at.y + 4.0
	for i in roundi(4.0 * much):                             # the white of the water that is torn up
		var side := -1.0 if i % 2 == 0 else 1.0
		var b := _new(WldInk.PUFF, at + Vector2(side * (12.0 + 10.0 * i) * tall, -8.0 * tall), Color(paint.lerp(lit.call(Color.WHITE, at), 0.5), 0.8), 20, under)
		b.v = Vector2(side * 1.6, -2.4 * much) * tall
		b.long = 24.0 * (0.6 + much) * tall
		b.wide = b.long * 0.8
		b.grows = 0.05
		b.drag = 0.9
		b.keeps = 0.1


## Drops of ink: a foe of ink or paper is struck, a pencil breaks.
func ink(at: Vector2, push: Vector2, much: float = 0.5) -> void:
	for i in roundi(3.0 + 10.0 * much):
		var b := _new(WldInk.DROP, at, lit.call(INK, at), 70, over)
		b.v = (push.normalized() * _dice.randf_range(1.0, 7.0) + Vector2(_dice.randf_range(-2.5, 2.5), _dice.randf_range(-6.5, -1.0))) * tall
		b.along = true
		b.long = _dice.randf_range(5.0, 12.0) * tall
		b.wide = b.long * 0.6
		b.fall = 0.36 * tall
		b.keeps = 0.6
		b.ground = floor_at.call(at)


## Bits of what was struck, in its own dull colours. `what`: a word of STUFF, as the materials of kit feel and kit sound.
func chips(at: Vector2, push: Vector2, weight: int, what: String = "cloth") -> void:
	if what == "ink":
		return ink(at, push, weight * 0.2)
	var paints: Array = STUFF.get(what, STUFF.cloth)
	for i in CHIPS[clampi(weight, 1, 4)] / (2 if ActJuice.calm else 1):
		var b := _new(WldInk.LEAF if what in ["cloth", "paper", "wood"] else WldInk.DROP, at, lit.call(paints[i % 2], at), _dice.randi_range(34, 54), under)
		b.v = (push.normalized() * _dice.randf_range(1.5, 8.0) + Vector2(_dice.randf_range(-2.0, 2.0), _dice.randf_range(-6.5, -1.5))) * tall
		b.long = _dice.randf_range(5.0, 10.0) * tall
		b.wide = b.long * (0.26 if what == "wood" else 0.48)
		b.fall = 0.34 * tall
		b.drag = 0.97
		b.turn = _dice.randf_range(0.0, TAU)
		b.spin = _dice.randf_range(-0.35, 0.35)
		b.flat = what in ["cloth", "paper"]
		b.ground = floor_at.call(at)


## A beaten foe goes to leaves and ash, from the feet up. feet: where he stood; high: px he was tall; over_steps: until the last one comes loose.
func leaves(feet: Vector2, high: float, over_steps: int = 24) -> void:
	for i in LEAVES / (2 if ActJuice.calm else 1):
		var up := _dice.randf()
		var ash := i % 5 == 4
		var at := feet + Vector2(_dice.randf_range(-0.20, 0.20), -0.04 - 0.86 * up) * high
		var b := _new(WldInk.PUFF if ash else WldInk.LEAF, at, lit.call(FALLEN[5 if ash else _dice.randi() % 5], at), LEAF_LIFE + _dice.randi_range(-12, 14), under)
		b.age = -int((0.05 + 0.85 * up) * over_steps)           # it is not loose yet
		b.v = Vector2(_dice.randf_range(-0.8, 0.8), _dice.randf_range(-1.9, -0.3)) * tall
		b.long = (_dice.randf_range(5.0, 8.0) if ash else _dice.randf_range(8.0, 15.0)) * tall
		b.wide = b.long * (0.9 if ash else _dice.randf_range(0.42, 0.62))
		b.fall = 0.030 * tall
		b.drag = 0.975
		b.blown = 1.0
		b.turn = _dice.randf_range(0.0, TAU)
		b.spin = _dice.randf_range(-0.11, 0.11)
		b.flat = not ash
		b.ground = floor_at.call(at)
		b.keeps = 0.7


func _new(kind: int, at: Vector2, colour: Color, lives: int, into: Array[Bit]) -> Bit:
	var b := Bit.new()
	b.kind = kind
	b.at = at
	b.colour = colour
	b.all = maxi(lives, 2)
	b.own = _dice.randi_range(0, WldInk.SEEDS - 1)
	if count() >= MOST:
		(under if not under.is_empty() else over).pop_front()
	into.append(b)
	return b


# --- each step --------------------------------------------------------------------------------------------------------------------------------

func step() -> void:
	over = _go(over, true)
	for w in bows:
		w.age += 1
	bows = bows.filter(func(w: Dictionary) -> bool: return w.age < 17)
	if ActStep.running():
		under = _go(under, false)
	queue_redraw()
	low.queue_redraw()


func _go(list: Array[Bit], light: bool) -> Array[Bit]:
	var out: Array[Bit] = []
	for b in list:
		if light and b.kind == WldInk.DROP and not ActStep.running():
			out.append(b)
			continue
		b.age += 1
		if b.age >= b.all:
			continue
		out.append(b)
		if b.age <= 0 or b.rests:
			continue
		b.at += b.v
		b.v = b.v * b.drag + Vector2(0.0, b.fall)
		if b.blown > 0.0:
			b.v.x += (float(wind.call(b.at.x)) * b.blown - b.v.x * 0.02 * b.blown) * 0.10
		b.turn += b.spin
		if b.grows > 0.0:
			b.long *= 1.0 + b.grows
			b.wide *= 1.0 + b.grows
			b.grows *= 0.90
		if b.at.y >= b.ground - 1.0 and b.v.y > 0.0:
			if b.kind == WldInk.DROP and b.along:            # a drop is gone when it is down
				b.age = b.all - 1
			b.at.y = b.ground
			b.rests = true
			b.v = Vector2.ZERO
	return out


func _paint(list: Array[Bit], on: CanvasItem) -> void:
	for b in list:
		if b.age < 0:
			continue
		var t := float(b.age) / b.all
		var c := b.colour
		c.a *= 1.0 if t < b.keeps else 1.0 - (t - b.keeps) / (1.0 - b.keeps)
		var dir := b.v.normalized() if b.along and b.v != Vector2.ZERO else Vector2.from_angle(b.turn)
		var long := b.long
		var side := b.wide
		if b.along and b.kind == WldInk.SPARK:
			long = maxf(b.long * clampf(b.v.length() / (9.0 * tall), 0.35, 2.2), b.wide)
		if b.flat:                                           # it turns over in the air; at rest it lies
			side *= 0.35 if b.rests else 0.25 + 0.75 * absf(sin(b.turn * 0.9 + b.own))
		if b.rests:
			dir = Vector2(dir.x if absf(dir.x) > 0.3 else 0.3, dir.y * 0.25).normalized()
		_ink.thing(b.kind, b.at, dir * long, dir.orthogonal() * -side, c, b.own)
	_ink.flush(on)


func _draw() -> void:
	for w in bows:
		var left := clampf((17 - w.age) / 10.0, 0.0, 1.0)
		var place := Transform2D(Vector2(-w.way, 0), Vector2(0, 1), w.at).scaled_local(Vector2.ONE * 120.0 * tall * (1.0 if ActJuice.calm else 0.9 + 0.1 * minf(w.age / 4.0, 1.0)))
		WldInk.stamp(self, _bow[0], place, Color(w.line, left))
		WldInk.stamp(self, _bow[1], place, Color(w.colour, left))
	_paint(over, self)

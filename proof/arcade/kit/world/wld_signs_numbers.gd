class_name WldNumbers
extends Node2D
## What a blow took, in the lettering of our own hand (WldHand): written in a few steps close to where the blow landed, risen a little, then it stands
## still, and at the end all of it goes together in 7 steps while it rises 10 px more. Blows that follow each other on one foe are one number that grows.
##   numbers.say("12", at, 1, push)                     weight 1 to 4: the heavier the blow, the larger; "great" ones have another paint and a stroke under them
##   numbers.say("6", at, 1, push, "health", foe)       is added to the number of that foe that is still written on; a great one stands alone
## Kinds: health (a foe's), own (the hero's: with a minus, in red chalk), gift (with a plus, leaf green).

class One:
	var text: String
	var at: Vector2
	var home: Vector2
	var weight: int
	var kind: String
	var age: int = 0
	var all: int
	var who: int = 0
	var sum: int = 0
	var own: int = 0
	var lean: float = 0.0
	var since: int = 0                 # steps since a blow was added
	var hit: Vector2
	var away: float = 0.0
	var goal: Vector2
	var goes: bool = false

const HIGH: Array[float] = [0.0, 0.20, 0.235, 0.31, 0.41]   # body heights of the hero (240 px), by weight
const LEAST: float = 48.0              # px of 1080 lines: 32 on a small phone
const WRITTEN: int = 5                 # steps until it is written
const LASTS: Array[int] = [0, 42, 48, 62, 78]
const DRIES: int = 7                   # its last steps: all of it gets thinner together
const LIFTS: float = 10.0              # px of 1080 lines it rises in them
const FROM: float = 40.0               # px of a hero of 240 between the blow and the foot of its number
const NEAR: float = 150.0              # and so far a foe may have come before its next blow begins a new number
const RISES: int = 13                  # steps
const RISE: float = 0.13               # body heights at most: on a longer way it would run through the others
const MOST: int = 9
const EACH: int = 2                    # numbers that stand over one foe; the oldest dries when another comes
const FACE: float = 0.45               # upper part of a figure that its own number leaves free
const SIDES: Array[Vector2] = [Vector2(0, 0), Vector2(1, 1.4), Vector2(-1, 2.2), Vector2(2, 3.0), Vector2(-2, 4.0)]      # beside it, in its own breadth, and how much rather it would go up
const YIELDS: float = 20.0             # px of a hero of 240 a step: when somebody comes under it with his stroke of health, a number glides to the next free place
const TOGETHER: int = 40               # steps after which the next blow on the same foe begins a new one
const LINE: Array[Color] = [Color("2f2833"), Color("2f2833"), Color("2f2833"), Color("4a2a1c"), Color("48180f")]      # under the paint, by weight
const PAINT: Dictionary = {"health": Color("f8ecd0"), "own": Color("d2452c"), "gift": Color("9dbb58")}
const GREAT: Array[Color] = [Color("f8ecd0"), Color("f8ecd0"), Color("f8ecd0"), Color("f3b84e"), Color("ee7a34")]
const LIGHT: Color = Color("fff6df")

var tall: float = 1.0
var lines: float = 1080.0              # of the picture
var lit: Callable = func(paint: Color, _at: Vector2) -> Color: return paint
var list: Array[One] = []
var taken: Array[Rect2] = []           # where marks and health stand: no number goes there
var figures: Dictionary = {}           # who -> Rect2 of everybody: a number steps aside when somebody else than its own foe stands behind it
var view: Rect2 = Rect2(-1e7, -1e7, 2e7, 2e7)      # what is seen: all of a number is written in it
var _count: int = 0


func _init() -> void:
	z_as_relative = false
	z_index = 49
	material = WldInk.material()


## px of a digit for a hero so many px tall.
static func high(hero_px: float, weight: int, of_lines: float = 1080.0) -> float:
	return maxf(hero_px * HIGH[clampi(weight, 1, 4)], LEAST * of_lines / 1080.0)


func say(text: String, at: Vector2, weight: int = 1, push: Vector2 = Vector2.ZERO, kind: String = "health", who: int = 0, _small: bool = false) -> void:
	weight = clampi(weight, 1, 4)
	if who != 0 and kind == "health" and weight < 4:
		for o in list:
			if o.who == who and o.sum > 0 and o.since < TOGETHER and o.age < o.all - DRIES and o.hit.distance_to(at) < NEAR * tall:
				o.sum += int(text)
				o.text = str(o.sum)
				o.weight = maxi(o.weight, weight)
				o.age = mini(o.age, RISES)
				o.since = 0
				o.all = o.age + LASTS[o.weight]
				return
	var o := One.new()
	o.text = text
	o.weight = weight
	o.kind = kind
	o.who = who
	o.sum = int(text) if kind == "health" and weight < 4 else 0
	o.hit = at
	o.away = signf(push.x)
	o.all = LASTS[weight]
	_count += 1
	o.own = _count % WldHand.HANDS
	o.lean = [-0.07, 0.04, -0.03, 0.06][o.own]
	o.at = at
	if who != 0:                                             # before a great one all the others over that foe make room
		var his := list.filter(func(other: One) -> bool: return other.who == who and other.age < other.all - DRIES)
		for i in his.size() if weight == 4 else his.size() - EACH + 1:
			his[i].all = his[i].age + DRIES
	var size := high(240.0 * tall, weight, lines)
	o.at = at + Vector2(signf(push.x) * 0.55, -0.83) * FROM * tall
	o.home = _free(o.at - Vector2(0, RISE * 240.0 * tall), size, WldHand.wide(text) * size, who, signf(push.x))
	list.append(o)
	while list.size() > MOST:
		list.pop_front()


## A place where no other number stands, no mark, no stroke of health and no head, inside the picture: the nearest one, above it first, then beside it on
## the side away from whoever struck, then higher and higher. Two beside each other would be read as one, so there is air between them.
func _free(at: Vector2, size: float, wide: float, who: int, away: float, own: One = null) -> Vector2:
	var half := Vector2(wide * 0.5 + size * 0.45, size)
	var room := Rect2(view.position + Vector2(half.x, size * 1.2), view.size - Vector2(half.x * 2.0, size * 1.6))
	at = at.clamp(room.position, room.end)
	var shut: Array[Rect2] = taken.duplicate()
	shut.append_array(list.filter(func(o: One) -> bool: return o != own and o.age < o.all - DRIES).map(box))
	var also: Array[Rect2] = shut.duplicate()                # and, if there is such a place, before nobody else and not on the face of its own foe
	for id: int in figures:
		var r: Rect2 = figures[id]
		also.append(r if id != who else Rect2(r.position, r.size * Vector2(1.0, FACE)))
	for all: Array[Rect2] in [also, shut]:
		var best := INF
		var place := at
		for side in SIDES.size():
			for up in 17:
				var way := SIDES[side].x * (away if away != 0.0 else 1.0)
				var to := at + Vector2(way * (wide + size * 1.1), -up * size * 0.5)
				var costs := up * 0.5 + SIDES[side].y
				if costs < best and room.has_point(to) and not all.any(func(r: Rect2) -> bool: return r.intersects(Rect2(to - half, Vector2(half.x * 2.0, size)))):
					best = costs
					place = to
		if best < INF:
			return place
	return at


func box(o: One) -> Rect2:
	var size := high(240.0 * tall, o.weight, lines)
	var wide := WldHand.wide(o.text) * size
	return Rect2(o.home - Vector2(wide * 0.5, size), Vector2(wide, size))


func step() -> void:
	for o in list:
		o.age += 1
		o.since += 1
		if o.age < o.all - DRIES and taken.any(func(r: Rect2) -> bool: return r.intersects(box(o))):
			var size := high(240.0 * tall, o.weight, lines)
			o.goal = _free(o.goal if o.goes else o.home, size, WldHand.wide(o.text) * size, o.who, o.away, o)
			o.goes = true
		if o.goes:
			o.home = o.home.move_toward(o.goal, YIELDS * tall)
			o.goes = o.home != o.goal
	list = list.filter(func(o: One) -> bool: return o.age < o.all)
	queue_redraw()


## Where it is, how large, and how much of its paint is left. With calm it does not spring, it is only written.
func pose(o: One) -> Dictionary:
	var t := clampf(float(o.age) / RISES, 0.0, 1.0)
	var out := 1.0 - pow(1.0 - t, 3.0)
	var spring := 0.0 if ActJuice.calm else 0.24 * pow(1.0 - clampf(o.since / 7.0, 0.0, 1.0), 2.0) * (0.6 + 0.2 * o.weight)
	var left := clampf(float(o.all - o.age) / DRIES, 0.0, 1.0)
	var size := high(240.0 * tall, o.weight, lines) * (1.0 + spring)
	var at := o.home if ActJuice.calm else o.at.lerp(o.home, out) - Vector2(0, (1.0 - left) * LIFTS * lines / 1080.0)
	at.y = maxf(at.y, view.position.y + size * 1.15)                          # the picture may have gone down since: it stays in it
	return {"at": at, "size": size, "part": minf((o.age + 1.0) / WRITTEN, 1.0), "left": left}


func _draw() -> void:
	for o in list:
		var p := pose(o)
		var great := o.weight == 4 and o.kind == "health"
		var s := WldHand.write(o.text, {"part": p.part, "own": o.own, "bold": 1.2 if o.weight >= 3 else 1.05, "under": great})
		var place := Transform2D(o.lean, Vector2.ONE * float(p.size), 0.0, p.at)
		var paint: Color = GREAT[o.weight] if o.kind == "health" else PAINT.get(o.kind, PAINT.health)
		WldInk.stamp(self, s.line, place, WldInk.veiled(lit.call(LINE[o.weight if o.kind == "health" else 1], p.at), p.left))
		WldInk.stamp(self, s.fill, place, WldInk.veiled(lit.call(paint, p.at), p.left))
		if o.weight >= 3 or o.kind != "health":
			WldInk.stamp(self, s.light, place, WldInk.veiled(lit.call(paint.lerp(LIGHT, 0.62), p.at), p.left))

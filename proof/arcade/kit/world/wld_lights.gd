class_name WldLights
extends RefCounted
## Every light of a place in one list: lanterns, windows, ovens, lampions on their strings. All of them, or some, go out and come on with one call, one after the other along the way:
##   place.lamps_on(false, 6.0)                 all out, from left to right, in six seconds
##   place.lamps_on(false, 6.0, 5400.0)         the same, but it begins at x 5400 and goes on to both sides
##   place.lamps_near(at, 300.0, true)          just those round a spot come on again
##   place.lamp_changed.connect(f)              f(at: Vector2, on: bool) for each, for a sound or a word
## In level.txt:  lamps: out        they are out when one comes. A lamp that goes out flares up once, sinks, and leaves a thread of smoke.

const MOST: int = 256                 # lights of one place: so wide is the picture the shaders ask
const NONE: int = 255                 # the number of whatever is always as bright as the hour wants
const FLARE: int = 7                  # steps in which it flares up before it goes out
const SINKS: int = 22                 # steps until it is dark after that
const WAKES: int = 34                 # steps in which it comes on
const PUFFS: int = 40                 # steps that the thread of smoke is seen

var list: Array[Dictionary] = []      # {"at", "reach", "kind", "power": 0 to 1.4 now, "on", "wait": steps until it turns, "age": steps since then}
var texture: ImageTexture
var stirs: bool = false               # is one of them changing?
var _image: Image
var _stale: bool = true
var _embers: Array[int] = []
var _beat: int = 0


func _init() -> void:
	_image = Image.create_empty(MOST, 1, false, Image.FORMAT_L8)
	_image.fill(Color(1.0 / 1.5, 1.0 / 1.5, 1.0 / 1.5))
	texture = ImageTexture.create_from_image(_image)


## -> its number, for the shaders. kind: lamp, window, lampion, far. reach: px round it that it lights, 0 for one that only shines itself.
func add(at: Vector2, kind: String = "lamp", reach: float = 0.0) -> int:
	if list.size() >= NONE:
		return NONE
	if kind == "ember":
		_embers.append(list.size())
	list.append({"at": at, "reach": reach, "kind": kind, "power": 1.0, "on": true, "wait": -1, "age": 9999})
	return list.size() - 1


## What a corner of a mesh carries so that its light follows number n.
static func mark(n: int) -> float:
	return n / 255.0


func power(n: int) -> float:
	return list[n].power if n >= 0 and n < list.size() else 1.0


## which: the numbers; none said: all. from: x where it begins, NAN: at the first one.
func turn(on: bool, seconds: float = 0.0, from: float = NAN, which: Array = []) -> void:
	var these := which if not which.is_empty() else range(list.size())
	var start := from
	if is_nan(start):
		start = INF
		for n: int in these:
			start = minf(start, list[n].at.x)
	var order := these.filter(func(n: int) -> bool: return list[n].on != on or list[n].wait >= 0)
	order.sort_custom(func(a: int, b: int) -> bool: return absf(list[a].at.x - start) < absf(list[b].at.x - start) if absf(list[a].at.x - start) != absf(list[b].at.x - start) else a < b)
	var last := maxi(order.size() - 1, 1)
	for i in order.size():
		var l := list[order[i]]
		if seconds <= 0.0:
			l.on = on
			l.power = 1.0 if on else 0.0
			l.wait = -1
			l.age = 9999
		else:
			l.wait = 1 + int(seconds * 60.0 * pow(float(i) / last, 0.9))            # a little faster toward the end
	_stale = true
	stirs = true
	if seconds <= 0.0:
		step()


func near(at: Vector2, reach: float) -> Array:
	return range(list.size()).filter(func(n: int) -> bool: return list[n].at.distance_to(at) <= reach)


## How many of them burn or are about to.
func burning() -> int:
	var many := 0
	for l in list:
		many += int(l.on)
	return many


## -> the numbers of those that turned just now
func step() -> Array[int]:
	var turned: Array[int] = []
	_beat += 1
	for n in _embers:                                                               # a dying light is never still: it creeps, sinks, and comes again
		if list[n].on and list[n].age >= 9999 and list[n].wait < 0:
			list[n].power = creeps(_beat, n)
			_stale = true
	if not stirs and not (_stale and _beat % 3 == 0):
		return turned
	stirs = false
	for n in list.size():
		var l := list[n]
		if l.wait > 0:
			l.wait -= 1
			stirs = true
			if l.wait == 0:
				l.on = not l.on
				l.wait = -1
				l.age = 0
				turned.append(n)
		if l.age < 9999:
			l.age += 1
			var was: float = l.power
			l.power = wakes(l.age, n) if l.on else sinks(l.age, n)
			_stale = _stale or was != l.power
			if l.age > WAKES + PUFFS:
				l.age = 9999
			stirs = true
	if _stale:
		_stale = false
		for n in list.size():
			var v := clampf(list[n].power / 1.5, 0.0, 1.0)
			_image.set_pixel(n, 0, Color(v, v, v))
		texture.update(_image)
	return turned


## The light of an ember, 0.45 to 1.25: slow, with a sudden shiver now and then.
static func creeps(beat: int, own: int) -> float:
	var t := beat / 60.0 + own * 3.1
	var slow := 0.5 + 0.5 * sin(t * 1.1 + 1.3 * sin(t * 0.37))
	var shiver := maxf(0.0, sin(t * 0.63 + 2.0) - 0.72) / 0.28 * sin(t * 21.0) * 0.16
	return clampf(0.62 + 0.55 * slow * slow + shiver, 0.45, 1.25)


## How bright it is so many steps after it began to go out: it flares, shakes and sinks.
static func sinks(age: int, own: int) -> float:
	if age <= FLARE:
		return 1.0 + 0.40 * sin(PI * age / float(FLARE))
	var t := clampf((age - FLARE) / float(SINKS), 0.0, 1.0)
	return (1.0 - t) * (1.0 - 0.45 * maxf(0.0, sin(age * 0.9 + own * 1.7))) if t < 1.0 else 0.0


static func wakes(age: int, own: int) -> float:
	var t := clampf(age / float(WAKES), 0.0, 1.0)
	return 1.0 if t >= 1.0 else clampf(t * t * (1.0 + 0.5 * sin(age * 0.7 + own)) + 0.35 * exp(-pow((t - 0.12) * 14.0, 2.0)), 0.0, 1.3)


## 0 to 1: how strong the thread of smoke is that a lamp leaves which just went out.
func puff(n: int) -> float:
	var l := list[n]
	return 0.0 if l.on or l.age < FLARE or l.age > FLARE + PUFFS else sin(PI * (l.age - FLARE) / float(PUFFS))

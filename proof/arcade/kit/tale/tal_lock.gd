class_name TalLock
extends RefCounted
## The small game of a lock, rules only: a light glides to and fro over a row of reeds; press while it is over the gap, and the pin sinks.
##   var lock := TalLock.new(3, 7)          so many pins, a seed        every step: lock.step(); on a press: lock.press() -> "pin", "open" or "miss"
## A miss brings up one pin again. After each miss the gap grows a little, so it opens for everybody in the end; nothing is ever lost by it.
## `calm`: half as fast and a wide gap.

const TURN: int = 150                    # steps for one way to and fro, with the first pin
const FASTER: float = 0.84               # each pin takes so much of the time of the one before
const GAP: float = 0.2                   # width of the first gap, the row is 1
const NARROWER: float = 0.86
const LEAST: float = 0.09

var pins: int
var done: int = 0
var misses: int = 0
var steps: int = 0
var gap_at: float = 0.5
var calm: bool = false
var _dice := RandomNumberGenerator.new()


func _init(how_many: int, seed_: int, is_calm: bool = false) -> void:
	pins = clampi(how_many, 0, 5)
	calm = is_calm
	_dice.seed = seed_
	_new_gap()


func is_open() -> bool:
	return done >= pins


func _new_gap() -> void:
	var w := gap() * 0.5
	gap_at = _dice.randf_range(0.08 + w, 0.92 - w)
	steps = 0


## Width of the gap now.
func gap() -> float:
	return clampf(maxf(GAP * pow(NARROWER, done), LEAST) * (1.7 if calm else 1.0) + 0.03 * misses, LEAST, 0.6)


func turn() -> int:
	return roundi(TURN * pow(FASTER, done) * (2.0 if calm else 1.0))


## Where the light is, 0 to 1; softly round at both ends.
func light() -> float:
	return 0.5 - 0.5 * cos(TAU * steps / turn())


func is_over() -> bool:
	return absf(light() - gap_at) <= gap() * 0.5


func step() -> void:
	steps += 1


func press() -> String:
	if is_open():
		return "open"
	if not is_over():
		misses += 1
		done = maxi(done - 1, 0)
		_new_gap()
		return "miss"
	done += 1
	if is_open():
		return "open"
	_new_gap()
	return "pin"

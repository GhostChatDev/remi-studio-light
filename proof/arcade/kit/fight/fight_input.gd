class_name FightInput
extends RefCounted
## The buttons of a fight as bits, directions as seen from the fighter, and the reader of motions.
## Directions use the number pad of a keyboard: 6 is toward the other fighter, 4 away, 2 down, 8 up, 5 nothing.
## A fighter keeps its last 16 directions as runs: start step * 16 + direction, newest at `head`.

const UP: int = 1
const DOWN: int = 2
const LEFT: int = 4
const RIGHT: int = 8
const LP: int = 16
const RP: int = 32
const LK: int = 64
const RK: int = 128
const AUX1: int = 256   # shortcut for the lantern mode
const AUX2: int = 512   # shortcut for the super
const BUTTONS: int = LP | RP | LK | RK | AUX1 | AUX2

const NAMES: Dictionary = {"LP": LP, "RP": RP, "LK": LK, "RK": RK, "AUX1": AUX1, "AUX2": AUX2}
const RUNS: int = 16

## Motions as bits, so one press can carry all that were true at that moment.
const MOTIONS: Dictionary = {"236": 1, "214": 2, "623": 4, "41236": 8, "63214": 16, "236236": 32, "[4]6": 64, "[2]8": 128, "66": 256, "44": 512}
const M_66: int = 256
const M_44: int = 512
const CHARGE_STEPS: int = 40       # how long back or down must be held
const CHARGE_KEEP: int = 10        # how long a charge lives after letting go
const LATE_PRESS: int = 6          # the button may come this many steps after the last direction

## Sets of directions as bits (1 << direction).
const D2: int = 1 << 2
const D3: int = 1 << 3
const D1: int = 1 << 1
const D4: int = 1 << 4
const D5: int = 1 << 5
const D6: int = 1 << 6
const D_FWD: int = (1 << 3) | (1 << 6) | (1 << 9)
const D_BACK: int = (1 << 1) | (1 << 4) | (1 << 7)
const D_DOWN: int = (1 << 1) | (1 << 2) | (1 << 3)
const D_UP: int = (1 << 7) | (1 << 8) | (1 << 9)

## What to look for, first to last, and the longest time between leaving the first direction and the press.
const SHAPES: Array = [
	[1, [D2, D3, D6 | (1 << 9)], 14],
	[2, [D2, D1, D4 | (1 << 7)], 14],
	[4, [D6 | D3, D2 | D1, D3], 15],
	[8, [D4, D2, D6 | (1 << 9)], 22],
	[16, [D6, D2, D4 | (1 << 7)], 22],
	[32, [D2, D3 | D6, D2, D3, D6 | (1 << 9)], 30],
]


## Bits of the screen to a number-pad direction seen from a fighter who looks right or left. Opposites cancel out.
static func direction(bits: int, looks_right: bool) -> int:
	var across: int = ((bits >> 3) & 1) - ((bits >> 2) & 1)
	if not looks_right:
		across = -across
	return 5 + across + 3 * ((bits & 1) - ((bits >> 1) & 1))


## A direction and buttons back to bits of the screen. For the computer player, tests and replays.
static func bits_for(dir: int, buttons: int, looks_right: bool) -> int:
	var across: int = (dir - 1) % 3 - 1
	@warning_ignore("integer_division")
	var high: int = (dir - 1) / 3 - 1
	if not looks_right:
		across = -across
	return buttons | (RIGHT if across > 0 else (LEFT if across < 0 else 0)) | (UP if high > 0 else (DOWN if high < 0 else 0))


## Every motion that is finished at this step, as bits of MOTIONS.
static func motions(runs: PackedInt64Array, head: int, now: int) -> int:
	var found: int = 0
	for shape: Array in SHAPES:
		if _drawn(runs, head, now, shape[1], shape[2]):
			found |= shape[0]
	if _charged(runs, head, now, D_BACK, D_FWD):
		found |= 64
	if _charged(runs, head, now, D_DOWN, D_UP):
		found |= 128
	return found | double_tap(runs, head, now)


## 66 or 44: the same direction twice with nothing between, each quick.
static func double_tap(runs: PackedInt64Array, head: int, now: int) -> int:
	var last: int = runs[head] & 15
	if last != 6 and last != 4:
		return 0
	var gap: int = runs[(head + 15) & 15]
	var first: int = runs[(head + 14) & 15]
	if (gap & 15) != 5 or (first & 15) != last:
		return 0
	var second_at: int = runs[head] >> 4
	if second_at - (gap >> 4) > 9 or (gap >> 4) - (first >> 4) > 12 or now - second_at > 12:
		return 0
	return M_66 if last == 6 else M_44


## Steps the run `back` places ago lasted (0 = the one that still goes on).
static func run_length(runs: PackedInt64Array, head: int, now: int, back: int) -> int:
	var until: int = now if back == 0 else runs[(head - back + 1) & 15] >> 4
	return until - (runs[(head - back) & 15] >> 4)


## Looks backwards for the shape. Directions in between do not hurt, only time does.
static func _drawn(runs: PackedInt64Array, head: int, now: int, sets: Array, window: int) -> bool:
	var want: int = sets.size() - 1
	var ended: int = now
	for i in RUNS:
		var run: int = runs[(head - i) & 15]
		if now - ended > (LATE_PRESS if want == sets.size() - 1 else window):
			return false
		if (int(sets[want]) >> (run & 15)) & 1:
			want -= 1
			if want < 0:
				return true
		elif want == sets.size() - 1 and ((D_FWD | D_BACK) >> (run & 15)) & 1:
			return false   # another direction came after the last one: not this motion any more
		ended = run >> 4
	return false


static func _charged(runs: PackedInt64Array, head: int, now: int, held: int, then: int) -> bool:
	if not (then >> (runs[head] & 15)) & 1:
		return false
	var ended: int = runs[head] >> 4
	if now - ended > LATE_PRESS:
		return false
	var total: int = 0
	for i in range(1, RUNS):
		var run: int = runs[(head - i) & 15]
		var until: int = runs[(head - i + 1) & 15] >> 4
		if (held >> (run & 15)) & 1:
			total += until - (run >> 4)
			if total >= CHARGE_STEPS:
				return true
		elif total > 0 or ended - (run >> 4) > CHARGE_KEEP:
			return false
	return false


## Text such as "236+LP+RP" to {motion, dir, buttons}; an empty dictionary when it cannot be read.
static func parse(text: String) -> Dictionary:
	var out: Dictionary = {"motion": 0, "dir": 5, "buttons": 0}
	for part in text.split("+", false):
		if NAMES.has(part):
			out.buttons |= int(NAMES[part])
		elif MOTIONS.has(part):
			out.motion = int(MOTIONS[part])
		elif part.length() == 1 and part >= "1" and part <= "9":
			out.dir = part.to_int()
		else:
			return {}
	return out if out.buttons != 0 else {}

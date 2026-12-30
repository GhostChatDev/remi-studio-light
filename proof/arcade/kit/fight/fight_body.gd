class_name FightBody
extends RefCounted
## Everything the rules know about one fighter, whole numbers only, and view(): what the picture should show.

enum State { STAND, WALK_F, WALK_B, CROUCH, RISE, RUN, DASH, BACKDASH, SIDE, SIDEWALK, PREJUMP, AIR, LAND, ATTACK,
	HIT, BLOCK, LAUNCHED, SPLAT, CRUMPLE, DOWN, GETUP, ROLL, HOLD, HELD, TECH }

const STATE_NAMES: Array[String] = ["stand", "walk_f", "walk_b", "crouch", "rise", "run", "dash", "backdash", "side", "sidewalk", "prejump", "air", "land", "attack",
	"hit", "block", "launched", "splat", "crumple", "down", "getup", "roll", "hold", "held", "tech"]
## How far the feet of the walking clips carry in one round of the loop, mm. The same as RigClips.stride().
const STRIDES: Dictionary = {"walk_f": 460, "walk_b": 420, "run": 2650}
const FALL_TO: int = 450         ## mm above the floor where a falling body begins to stretch out
const TOUCH: int = 280           ## place in "knockdown" (0..1000) where the back meets the floor
const CRUMPLED: int = 640        ## place in "ko" where the knees and the back have given way
const SETTLE: int = 22             ## steps from the touch until it lies still
## The parts of the state that are saved, in this order. A test compares this list with the variables below.
const SAVED: Array[String] = ["x", "y", "z", "face_x", "face_z", "hp", "meter", "state", "t", "dur", "move_id", "contact", "contact_t", "queued", "pause",
	"vy", "air_v", "dir_x", "dir_z", "push_left", "combo", "combo_damage", "taken", "taken_damage", "juggle", "extender", "bounce", "locked", "armor_left",
	"glow", "glow_used", "marks", "low", "hit_level", "dir", "held", "buf_btn", "buf_dir", "buf_motion", "buf_age", "last_btn", "last_step", "grab", "side_dir",
	"head"]

# where it is (mm) and where it looks (length 1000)
var x: int = 0
var y: int = 0
var z: int = 0
var face_x: int = 1000
var face_z: int = 0

var hp: int = 0
var meter: int = 0
var state: int = State.STAND
var t: int = 0                 # steps in this state; 1 is the first step of a move
var dur: int = 0               # how long this state lasts, when it has an end
var move_id: int = -1          # place in data.moves, -1 for none
var contact: int = 0           # what this move did: 0 nothing yet, 1 hit, 2 blocked, 3 armour took it
var contact_t: int = 0
var queued: int = -1           # follow-up that will start
var pause: int = 0             # hit pause steps left

var vy: int = 0
var air_v: int = 0             # mm per step along dir_x, dir_z
var dir_x: int = 1000          # where a push or a flight goes
var dir_z: int = 0
var push_left: int = 0         # mm still to slide

var combo: int = 0             # hits this fighter has landed in the combo that runs now
var combo_damage: int = 0
var taken: int = 0             # hits it has taken in the combo against it
var taken_damage: int = 0
var juggle: int = 0            # juggle points used
var extender: int = 0          # the one ground bounce or wall splat of this combo is used
var bounce: int = 0            # will bounce when it touches the floor
var locked: int = 0            # falls and cannot be hit until it lies: the combo is over by rule

var armor_left: int = 0
var glow: int = 0              # steps the lantern still burns
var glow_used: int = 0
var marks: int = 0             # marks set with the lantern, 0..3
var low: int = 0               # hit or guard while crouching
var hit_level: int = 1         # height of the last hit, for the picture

# buttons
var dir: int = 5               # number pad, 6 is toward the other fighter
var held: int = 0
var buf_btn: int = 0           # press that waits for its chance
var buf_dir: int = 5
var buf_motion: int = 0
var buf_age: int = 0
var last_btn: int = 0          # buttons of the last few steps, to join two that came nearly together
var last_step: int = -100
var grab: int = 0              # buttons pressed while held by a throw
var side_dir: int = 0          # -1 into the picture, 1 out of it
var head: int = 0
var runs: PackedInt64Array = []

# only for the picture, set by the fight, not saved
var looks_right: bool = true   # toward the right of the picture
var cheers: bool = false       # has won this round

var who: int = 0
var data: FightData


func _init(number: int, character: FightData) -> void:
	who = number
	data = character
	runs.resize(FightInput.RUNS)


func move() -> FightMove:
	return data.moves[move_id] if move_id >= 0 else null


func state_name() -> String:
	return STATE_NAMES[state]


## Name of the move it does now, "" for none.
func move_name() -> String:
	return data.moves[move_id].id if move_id >= 0 else ""


## May start something new at this moment.
func is_free() -> bool:
	return state <= State.RUN


func is_stunned() -> bool:
	return state >= State.HIT and state <= State.DOWN or state == State.HELD


func in_air() -> bool:
	return y > 0 or state == State.AIR or state == State.LAUNCHED


## Lowest and highest point that can be hit.
func hurt_low() -> int:
	if state == State.ATTACK:
		var m: FightMove = data.moves[move_id]
		if t >= m.hop_from and t <= m.hop_to:
			return y + 450
	return y


func hurt_high() -> int:
	match state:
		State.CROUCH:
			return 1050
		State.HIT, State.BLOCK:
			return 1050 if low else 1700
		State.ATTACK:
			var m: FightMove = data.moves[move_id]
			return y + (1050 if m.low_body or t >= m.duck_from and t <= m.duck_to else 1700)
		State.LAUNCHED:
			return y + 650
		State.DOWN:
			return 300
		State.AIR:
			return y + 1500
	return y + 1700


func save_into(out: PackedInt64Array) -> void:
	out.append_array([x, y, z, face_x, face_z, hp, meter, state, t, dur, move_id, contact, contact_t, queued, pause,
		vy, air_v, dir_x, dir_z, push_left, combo, combo_damage, taken, taken_damage, juggle, extender, bounce, locked, armor_left,
		glow, glow_used, marks, low, hit_level, dir, held, buf_btn, buf_dir, buf_motion, buf_age, last_btn, last_step, grab, side_dir,
		head])
	out.append_array(runs)


## Reads itself back; returns the place after its last number.
func load_from(s: PackedInt64Array, at: int) -> int:
	for i in SAVED.size():
		set(SAVED[i], s[at + i])
	at += SAVED.size()
	runs = s.slice(at, at + FightInput.RUNS)
	return at + FightInput.RUNS


## Clip, phase and place in the phase (0..1000), for the bodies of the contract.
@warning_ignore("integer_division")
func view() -> Dictionary:
	match state:
		State.ATTACK, State.HOLD:
			return _view_move()
		State.WALK_F:
			return _walk("walk_f", data.walk_f)
		State.WALK_B:
			return _walk("walk_b", data.walk_b)
		State.RUN:
			return _walk("run", data.run)
		State.SIDEWALK:
			return _walk("walk_f", 34)
		State.CROUCH:
			return _loop("crouch", 60)
		State.BLOCK:
			return _loop("block_low" if low else "block_high", maxi(1, dur))
		State.DASH:
			return _whole("dash")
		State.BACKDASH:
			return _whole("backdash")
		State.SIDE:
			return _whole("side_step_l" if (side_dir < 0) == looks_right else "side_step_r")
		State.ROLL:
			return _whole("roll", 45, 74)
		State.PREJUMP:
			return _phase("jump", "startup", t, dur * 2)
		State.AIR:
			if t < 4:   # the first half of the clip bends the knees, the second leaves the floor
				return _phase("jump", "startup", 4 + t, 8)
			return _phase("jump", "active", clampi(600 - vy * 5, 0, 1000), 1000) if vy > -40 else _loop("fall", 30)
		State.LAND:
			return _phase("land", "recovery", t, dur)
		State.GETUP:
			return _whole("get_up", 60, 85)
		State.HIT:
			return _phase("hit_crouch" if low else ["hit_high", "hit_mid", "hit_low"][hit_level], "stun", t, dur)
		State.LAUNCHED:
			if vy > 20:   # still at the floor it only bends back; it tips over on the way up, clear of the one who struck
				return _phase("launched", "stun", clampi(mini(1000 - vy * 7, 120 + y * 2), 0, 1000), 1000)
			if locked or y < FALL_TO:   # flatter and lower with every step, so that it is at the floor when the rules say so
				return _phase("knockdown", "stun", TOUCH * (FALL_TO - mini(y, FALL_TO)) / FALL_TO, 1000)
			return _phase("hit_air", "stun", clampi(500 - vy * 5, 0, 1000), 1000)
		State.SPLAT:
			return _phase("wall_splat", "stun", t, dur)
		State.CRUMPLE:
			return _phase("ko", "stun", t * CRUMPLED, dur * 1000)
		State.DOWN:   # whoever comes here lies already, beaten or not: a small bounce, then still
			return _phase("knockdown", "stun", TOUCH + t * 45, 1000) if t < 16 else _loop("lie", 60)
		State.HELD:
			return _phase("thrown", "stun", t, dur)
		State.TECH:
			return _phase("hit_high", "stun", t, dur)
	return _loop("win" if cheers else "guard_idle", 60)


func _view_move() -> Dictionary:
	var m: FightMove = data.moves[move_id]
	if state == State.HOLD:
		return _phase(m.clip, "active" if t * 2 < dur else "recovery", t * 2 % maxi(1, dur), dur)
	if t < m.startup:
		return _phase(m.clip, "startup", t, m.startup)
	if t < m.startup + m.active:
		return _phase(m.clip, "active", t - m.startup + 1, m.active)
	return _phase(m.clip, "recovery", t - m.startup - m.active + 1, m.recovery)


@warning_ignore("integer_division")
func _phase(clip: String, phase: String, now: int, of: int) -> Dictionary:
	return {"clip": clip, "phase": phase, "t": clampi(now * 1000 / maxi(1, of), 0, 1000)}


func _loop(clip: String, length: int) -> Dictionary:
	return _phase(clip, "loop", t % length, length)


## A walking loop that turns as fast as the feet carry, so they do not slide.
func _walk(clip: String, speed: int) -> Dictionary:
	return _phase(clip, "loop", t * speed % int(STRIDES[clip]), STRIDES[clip])


## A clip with three phases spread over the whole state. The percent of the time when the second and the third begin.
func _whole(clip: String, second: int = 25, third: int = 75) -> Dictionary:
	var at: int = t * 100
	if at < dur * second:
		return _phase(clip, "startup", at, dur * second)
	if at < dur * third:
		return _phase(clip, "active", at - dur * second, dur * (third - second))
	return _phase(clip, "recovery", at - dur * third, dur * (100 - third))

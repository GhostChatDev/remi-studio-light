class_name GameFigure
extends RefCounted
## How one of the two looks and what he tells: the rules (kit/fight) know where he stands and what he does, this makes a picture and events of it.
## So light, dust and sounds of the kits hear the duel like any other fight, and none of them can change it.

const S := FightBody.State
## What he does, in the words that the rest of the game knows (hints, music, tests).
const WORDS: Dictionary = {S.CROUCH: "crouch", S.DASH: "dash", S.BACKDASH: "dash", S.PREJUMP: "air", S.AIR: "air", S.ATTACK: "attack", S.HIT: "hurt", S.BLOCK: "block",
	S.LAUNCHED: "hurt", S.DOWN: "down", S.GETUP: "down", S.HOLD: "throw", S.HELD: "hurt", S.TECH: "break"}

var who: ActBody
var body: FightBody
var middle: float                      # x of the middle of the stage, px
var floor_y: float
var other: FightBody                   # who holds him when he is thrown
var sim: GameFight
var repels: int = 0                    # how many blows he has repelled: from one side, from the other, in turns
var _rings: int = 0
var st: String = "stand"
var _was: int = S.STAND
var _move: int = -1
var _foot: int = 0
var _kick: bool = false                # his last blow was one with the leg
var _hurt: String = ""                 # how he takes this hit
var _face_down: bool = false
var _cheer: int = 0
var _swung: bool = false


func _init(actor: ActBody, of: FightBody, against: FightBody, a_middle: float, a_floor: float) -> void:
	who = actor
	body = of
	other = against
	middle = a_middle
	floor_y = a_floor


func at(x: int, y: int) -> Vector2:
	return Vector2(middle + x * GameBout.PX, floor_y - y * GameBout.PX).round()


## After every step of the rules.
func follow() -> void:
	var here := at(body.x, body.y) if body.state != S.HELD else _carried()
	if in_scene():
		here = _staged()
	who.vel = here - who.position
	who.position = here
	who.facing = 1 if body.looks_right else -1
	if in_scene():
		who.facing = sim.finish_way if sim.finish_by == body.who else -sim.finish_way
	who.on_floor = body.y == 0
	if body.state != S.BLOCK:
		_rings = repels
	if body.state == S.HIT and body.t == 0 and other.state == S.ATTACK:      # where it lands gives way: the head turns, the chin goes up, the body twists, or all of him
		var by := other.move()
		_hurt = {"cut_2": "hurt_chin", "hilt": "hurt_turn", "rise": "hurt_chin"}.get(by.id, "hurt_great" if by.weight >= 3 else "")
	if body.state == S.HELD and sim != null and in_scene():
		_face_down = _played().clip == "sink"
	elif not body.state in [S.DOWN, S.GETUP]:
		_face_down = false
	st = WORDS.get(body.state, "stand")
	if sim != null and body.state == S.HIT and sim.sway[body.who] > 0:
		st = "sway"
	elif sim != null and body.state == S.HIT and sim.bounced[body.who] > 0:
		st = "attack" if body.t == 0 else "sprung"
	elif in_scene() and body.state == S.HOLD and _played().phase == "active":
		st = "attack"                      # so the blade has its light
	who.set("st", st)                          # the feel of the kit asks him
	_tell()
	_was = body.state
	_cheer = _cheer + 1 if body.cheers and body.state <= S.RUN else 0
	if body.state == S.ATTACK:
		_kick = body.move().id in ["knee", "kick"]
	_move = body.move_id if body.state == S.ATTACK and body.t > 0 else -1


## A finish runs: both play the scene in GameBout.SCENES.
func in_scene() -> bool:
	return sim != null and sim.finish_by >= 0 and body.state in [S.HOLD, S.HELD]


func _scene() -> Dictionary:
	return GameBout.SCENES[(body if body.state == S.HOLD else other).move().id]


## Between two marks [step, value] of a scene.
static func _between(marks: Array, t: float, first: float) -> float:
	var from := [0, first]
	for m: Array in marks:
		if t < m[0]:
			return lerpf(from[1], m[1], smoothstep(0.0, 1.0, (t - from[0]) / float(m[0] - from[0])))
		from = m
	return from[1]


func _staged() -> Vector2:
	var t := float((body if body.state == S.HOLD else other).t)
	if body.state == S.HELD:
		return at(sim.finish_at, roundi(_between(_scene().get("lift", []), t, 0.0)))
	return at(sim.finish_at + sim.finish_way * roundi(_between(_scene().way, t, (sim.finish_from - sim.finish_at) * sim.finish_way)), 0)


## The clip of a scene at this step.
func _played() -> Dictionary:
	var t := (body if body.state == S.HOLD else other).t
	var rows: Array = _scene()["me" if body.state == S.HOLD else "they"]
	var i := rows.size() - 1
	while i > 0 and rows[i][0] > t:
		i -= 1
	var one: Array = rows[i]
	var until: int = rows[i + 1][0] if i + 1 < rows.size() else (body if body.state == S.HOLD else other).dur
	return {"clip": one[1], "phase": one[2], "t": lerpf(one[3], one[4], clampf((t - one[0]) / float(maxi(until - one[0], 1)), 0.0, 1.0))}


## The rules put whoever is thrown on the other side at the end of the hold. Here he flies there, over the shoulder.
func _carried() -> Vector2:
	var way := clampf((body.t / float(maxi(body.dur, 1)) - 0.30) / 0.70, 0.0, 1.0)
	var side := signf(body.x - other.x)
	return at(roundi(lerpf(body.x, other.x - side * 900.0, smoothstep(0.0, 1.0, way))), roundi(sin(way * PI) * 1100.0))


func _tell() -> void:
	var now := body.state
	if now == S.ATTACK:
		var m := body.move()
		if _move != body.move_id or body.t == 1:
			who.tell("wind", {"move": m.id, "weight": m.weight, "startup": m.startup})
			_swung = false
		if body.t >= m.startup and not _swung:           # told in the step of the contact too, when the time already stands still
			_swung = true
			who.tell("swing", {"move": m.id, "weight": m.weight})
	elif now == S.HIT and body.t == 0 and _was == S.ATTACK and not _swung and sim != null and sim.bounced[body.who] == 1:      # repelled in the very step of the contact: it was a swing all the same
		_swung = true
		who.tell("swing", {"move": "cut", "weight": 1})
	if now == _was:
		if now in [S.WALK_F, S.WALK_B] and body.t % 16 == 8:
			_foot = 1 - _foot
			who.tell("step", {"foot": _foot, "speed": 0.0})
		return
	match now:
		S.DASH, S.BACKDASH: who.tell("dash", {"kind": "ground"})
		S.AIR when _was == S.PREJUMP: who.tell("jump", {"kind": "ground"})
		S.LAND: who.tell("land", {"weight": 1, "speed": 4.0})
		S.DOWN: who.tell("land", {"weight": 3, "speed": 6.0})
	if _was in [S.DASH, S.BACKDASH]:
		who.tell("dash_end")


## What the kit does not know: guard up, repel, sway, a blow that sprang back, staggering, a finish.
func _own_view() -> Dictionary:
	if in_scene():
		return _played()
	var i := body.who
	var part := clampf(body.t / float(maxi(body.dur, 1)), 0.0, 1.0)
	if sim != null:
		if sim.broken[i] > 0 and body.state == S.HIT:
			if body.t < 16:                    # first it throws him back
				return {"clip": "hurt_great", "phase": "stun", "t": body.t / 26.0}
			return {"clip": "stagger", "phase": "loop", "t": fposmod((body.t - 16) / 42.0 + 0.1, 1.0)}
		if body.state == S.HIT and body.t == 0 and sim.bounced[i] == 1:      # metal still on metal, then he springs back
			return {"clip": "row_5" if _kick else "clash", "phase": "active", "t": 0.0 if body.pause > 3 or _kick else 1.0}
		if body.state == S.TECH or body.state == S.HIT and sim.sway[i] + sim.bounced[i] > 0:
			return {"clip": ["recoil", "sway_under", "sway_over", "sway_aside"][sim.sway[i]], "phase": "active", "t": part}
		if body.state == S.BLOCK and _rings != repels:
			return {"clip": "repel_a" if repels % 2 == 1 else "repel_b", "phase": "stun", "t": part}
		if sim.guards[i] == 1 and body.state in [S.STAND, S.WALK_B, S.WALK_F]:
			return {"clip": "block_high", "phase": "loop", "t": 0.0}
	var v := body.view()
	v.t = v.t / 1000.0
	if v.clip == "win" and _cheer < 26:        # he looks down first, then the blade goes up
		return {"clip": "raise", "phase": "active", "t": _cheer / 26.0}
	if body.state == S.HIT and _hurt != "":
		v.clip = _hurt
	elif _face_down and body.state == S.DOWN:
		return {"clip": "sink", "phase": "stun", "t": 1.0}
	elif _face_down and body.state == S.GETUP:
		return {"clip": "sink", "phase": "stun", "t": lerpf(1.0, 0.0, part)}
	return v


## The line of light round him: gold for whoever goes through a blow, so that nobody wonders why it does not stop him; and a thin one in the moment in which
## a blow with the body lands, so that one sees whose limb it is. "": none.
func glows() -> String:
	if sim == null or body.state != S.ATTACK:
		return ""
	if body.armor_left > 0 and body.t <= body.move().startup:
		return "gold"
	return "light" if body.move().id in ["hilt", "knee", "kick"] and body.t >= body.move().startup - 1 and body.t < body.move().startup + body.move().active else ""


## For the picture: a clip of the sheet, its phase and the place in it.
func state(clock: int) -> Dictionary:
	var v := _own_view()
	var clip: String = v.clip
	if body.state == S.ATTACK and body.move().kind == FightMove.Kind.THROW:
		clip = "throw"
	clip = GameBout.CLIPS.get(clip, clip)
	var t: float = v.t
	if v.clip == "walk_b":                  # the same steps, backwards
		t = 1.0 - t
	if clip in ["on_guard", "win"]:
		t = who.round_at(clip, clock, 96.0)
	if body.state in [S.CROUCH, S.DOWN]:     # breathes
		t = who.round_at(clip, clock, 96.0) if v.phase == "loop" else t
	if clip in ["block_high", "block_low"] and body.state != S.BLOCK:
		t = who.round_at(clip, clock, 40.0)
	return {"clip": who.picture_of(clip), "phase": v.phase, "t": t, "facing": who.facing, "aim": Vector2(who.facing, 0), "shooting": false, "flash": false, "state": st,
		"attack": body.move().id if body.state in [S.ATTACK, S.HOLD] and body.move() != null else "", "charge": 0.0}

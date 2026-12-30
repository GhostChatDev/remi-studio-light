@warning_ignore_start("integer_division")
class_name FightSim
extends RefCounted
## A whole match between two fighters as pure rules: no nodes, no float, no engine physics.
## step() once per 1/60 s with the buttons of both. save() / load_state() copy everything, so an online game can go back.
##   var sim := FightSim.new(FightRules.arena_3d(), FightData.load_id("tove"), FightData.load_id("idris"), 1)
##   sim.step(FightInput.LP, 0)
## Events of the last step: {"id", "who", "x", "y", "z", "level", ...}. `who` did it, except for "land", "wall", "bound" and "ko": there it happened to `who`.

const PHASES: Array[String] = ["intro", "fight", "ko", "over"]
enum { INTRO, FIGHT, KO, OVER }
const HEAD_NUMBERS: int = 15

var rules: FightRules
var fighters: Array[FightBody] = []
var shots: Array[FightShot] = []
var events: Array[Dictionary] = []

var step_no: int = 0
var phase_id: int = INTRO
var phase_t: int = 0
var phase: String:
	get:
		return PHASES[phase_id]
var round: int = 1
var timer: int = 0                   # steps left in this round
var wins: PackedInt32Array = [0, 0]
var winner: int = -1                 # who won the match; -1 while it runs or for a draw
var round_winner: int = -1           # who won the last round; -1 for a draw
var flash: int = 0                   # steps the whole world stands still for a super
var rng: int = 1

## The line between the fighters, length 1000, always pointing to the right of the picture. The camera looks across it.
var right_x: int = 1000
var right_z: int = 0
var flip: int = 0                    # 1 = fighter 1 stands on the left of the picture
var gap: int = 0                     # mm between the fighters on the floor, and the same as an arrow from fighter 0 to 1
var rel_x: int = 0
var rel_z: int = 0


func _init(with_rules: FightRules, a: FightData, b: FightData, rng_seed: int) -> void:
	rules = with_rules
	rng = absi(rng_seed) * 2 + 1
	fighters = [FightBody.new(0, a), FightBody.new(1, b)]
	_start_round()


func _start_round() -> void:
	for b in fighters:
		if b.glow > 0:
			say_at("glow_end", b)
		var meter: int = b.meter
		var fresh := FightBody.new(b.who, b.data)
		for field in FightBody.SAVED:
			b.set(field, fresh.get(field))
		b.runs = fresh.runs
		for i in b.runs.size():
			b.runs[i] = step_no * 16 + 5
		b.meter = meter
		b.hp = b.data.hp
		b.x = rules.start_gap / 2 * (1 if b.who == 1 else -1)
	shots.clear()
	flip = 0
	right_x = 1000
	right_z = 0
	flash = 0
	timer = rules.round_steps
	phase_id = INTRO if rules.intro_steps > 0 else FIGHT
	phase_t = 0
	_measure()
	for b in fighters:
		FightAct.face(self, b)


func step(in_a: int, in_b: int) -> void:
	events.clear()
	step_no += 1
	var a: FightBody = fighters[0]
	var b: FightBody = fighters[1]
	if phase_id == OVER:
		return
	FightAct.read(self, a, in_a)
	FightAct.read(self, b, in_b)
	phase_t += 1
	if phase_id == INTRO and phase_t >= rules.intro_steps:
		phase_id = FIGHT
		phase_t = 0
		say("round", 0, a.x, 1500, a.z, 1)
	if flash > 0:
		flash -= 1
		return
	var a_was: int = a.x
	var b_was: int = b.x
	if b.state == FightBody.State.HOLD:   # who throws goes first, whichever number it has
		_one(b, a)
		_one(a, b)
	else:
		_one(a, b)
		_one(b, a)
	_push_apart(a, b)
	_walls(a, b)
	_walls(b, a)
	if rules.max_gap > 0:
		_keep_on_picture(a, b, a_was, b_was)
	_measure()
	if phase_id == FIGHT:
		FightHit.meet(self, a, b)
		if not shots.is_empty():
			FightHit.fly_shots(self)
	_flow(a, b)


func _one(b: FightBody, o: FightBody) -> void:
	if b.pause > 0:
		b.pause -= 1
	else:
		FightAct.act(self, b, o)


## The one place for chance in the rules.
func roll(sides: int) -> int:
	rng = (rng * 1103515245 + 12345) & 0x7fffffff
	return (rng >> 8) % sides


func say(id: String, who: int, x: int, y: int, z: int, level: int, more: Dictionary = {}) -> void:
	var event: Dictionary = {"id": id, "who": who, "x": x, "y": y, "z": z, "level": level}
	event.merge(more)
	events.append(event)


func say_at(id: String, b: FightBody, level: int = 1) -> void:
	say(id, b.who, b.x, b.y, b.z, level)


func other(b: FightBody) -> FightBody:
	return fighters[1 - b.who]


## Gap, line between the two, and who is on which side.
func _measure() -> void:
	var a: FightBody = fighters[0]
	var b: FightBody = fighters[1]
	rel_x = b.x - a.x
	rel_z = b.z - a.z
	gap = FightMath.length(rel_x, rel_z)
	if gap > 0:
		var along: int = rel_x * right_x + rel_z * right_z
		if along != 0:
			flip = 1 if along < 0 else 0
		if rules.depth:
			var sign: int = -1 if flip == 1 else 1
			right_x = rel_x * 1000 * sign / gap
			right_z = rel_z * 1000 * sign / gap
	_show_sides()


## Two facts only the picture needs.
func _show_sides() -> void:
	for b in fighters:
		b.looks_right = b.face_x * right_x + b.face_z * right_z >= 0
		b.cheers = phase_id >= KO and round_winner == b.who


func _push_apart(a: FightBody, b: FightBody) -> void:
	if a.state == FightBody.State.DOWN or b.state == FightBody.State.DOWN or a.state >= FightBody.State.HOLD or b.state >= FightBody.State.HOLD:
		return
	if absi(a.y - b.y) >= rules.air_push_height:
		return
	if (a.state == FightBody.State.LAUNCHED or b.state == FightBody.State.LAUNCHED) and absi(a.y - b.y) > 300:
		return
	var dx: int = b.x - a.x
	var dz: int = b.z - a.z
	var least: int = rules.push_radius * 2
	if absi(dx) >= least or absi(dz) >= least:
		return
	var away: int = FightMath.length(dx, dz)
	if away >= least:
		return
	var px: int = right_x
	var pz: int = right_z
	if away > 0:
		px = dx * 1000 / away
		pz = dz * 1000 / away
	elif roll(2) == 0:
		px = -px
		pz = -pz
	var part: int = mini((least - away + 1) / 2, 90)
	a.x -= px * part / 1000
	a.z -= pz * part / 1000
	b.x += px * part / 1000
	b.z += pz * part / 1000
	# someone with the back to the wall does not give way, so the other one takes the rest
	for pair: Array in [[a, b], [b, a]]:
		var me: FightBody = pair[0]
		var they: FightBody = pair[1]
		var over_x: int = me.x - clampi(me.x, -rules.half_x, rules.half_x)
		var over_z: int = me.z - clampi(me.z, -rules.half_z, rules.half_z)
		they.x -= over_x
		they.z -= over_z


## Keeps a fighter inside. What the wall takes from a slide goes to the attacker; what flies into it fast sticks to it.
func _walls(b: FightBody, o: FightBody) -> void:
	var over_x: int = b.x - clampi(b.x, -rules.half_x, rules.half_x)
	var over_z: int = b.z - clampi(b.z, -rules.half_z, rules.half_z)
	if over_x == 0 and over_z == 0:
		return
	b.x -= over_x
	b.z -= over_z
	if (b.state == FightBody.State.HIT or b.state == FightBody.State.BLOCK) and not o.in_air():
		o.x -= over_x
		o.z -= over_z
	elif b.state == FightBody.State.LAUNCHED and rules.wall_splat and b.extender == 0 and b.locked == 0 and b.air_v >= rules.splat_speed and b.hp > 0:
		b.state = FightBody.State.SPLAT
		b.t = 0
		b.dur = rules.splat_steps
		b.extender = 1
		b.bounce = 0
		b.vy = 0
		b.air_v = 0
		say_at("wall", b, 3)


## A 2D game never shows less than both fighters: who walks away stops at the edge,
## and when both do, each gives up his share of the way.
func _keep_on_picture(a: FightBody, b: FightBody, a_was: int, b_was: int) -> void:
	var over: int = absi(b.x - a.x) - rules.max_gap
	if over <= 0:
		return
	var toward: int = 1 if b.x > a.x else -1
	var a_went: int = maxi(0, (a_was - a.x) * toward)
	var b_went: int = maxi(0, (b.x - b_was) * toward)
	if a_went + b_went == 0:
		a_went = 1
		b_went = 1
	var both: int = a_went + b_went
	# rounded alike for both, so an odd mm in the middle is given up by both and nobody gains by his number
	a.x += (over * a_went * 2 + both) / (both * 2) * toward
	b.x -= (over * b_went * 2 + both) / (both * 2) * toward


func _flow(a: FightBody, b: FightBody) -> void:
	if phase_id == FIGHT:
		if rules.round_steps > 0:
			timer -= 1
		var time_up: bool = rules.round_steps > 0 and timer <= 0
		if a.hp > 0 and b.hp > 0 and not time_up:
			return
		var a_part: int = a.hp * b.data.hp   # the longer bar wins, as everybody can see it, not the larger number behind it
		var b_part: int = b.hp * a.data.hp
		if a_part == b_part or a.hp <= 0 and b.hp <= 0:
			round_winner = -1
			wins[0] += 1
			wins[1] += 1
		else:
			round_winner = 0 if a_part > b_part else 1
			wins[round_winner] += 1
		if time_up and a.hp > 0 and b.hp > 0:
			say("time", maxi(round_winner, 0), a.x, 1500, a.z, 1)
		for f in fighters:
			if f.hp <= 0:
				say_at("ko", f, 4)
		shots.clear()
		phase_id = KO
		phase_t = 0
	elif phase_id == KO and phase_t >= rules.ko_steps:
		if wins[0] >= rules.rounds_to_win or wins[1] >= rules.rounds_to_win:
			winner = -1 if wins[0] == wins[1] else (0 if wins[0] > wins[1] else 1)
			phase_id = OVER
			say("over", maxi(winner, 0), a.x, 1500, a.z, 1)
		else:
			round += 1
			_start_round()


## The whole state as numbers.
func save() -> PackedInt64Array:
	var out: PackedInt64Array = [step_no, phase_id, phase_t, round, timer, wins[0], wins[1], winner, round_winner, flash, rng, right_x, right_z, flip, shots.size()]
	fighters[0].save_into(out)
	fighters[1].save_into(out)
	for shot in shots:
		shot.save_into(out)
	return out


func load_state(s: PackedInt64Array) -> void:
	step_no = s[0]
	phase_id = s[1]
	phase_t = s[2]
	round = s[3]
	timer = s[4]
	wins = [s[5], s[6]]
	winner = s[7]
	round_winner = s[8]
	flash = s[9]
	rng = s[10]
	right_x = s[11]
	right_z = s[12]
	flip = s[13]
	var at: int = fighters[0].load_from(s, HEAD_NUMBERS)
	at = fighters[1].load_from(s, at)
	shots.clear()
	for i in s[14]:
		shots.append(FightShot.read(s, at))
		at += FightShot.NUMBERS
	events.clear()
	rel_x = fighters[1].x - fighters[0].x
	rel_z = fighters[1].z - fighters[0].z
	gap = FightMath.length(rel_x, rel_z)
	_show_sides()


## Two sims with the same number are in the same state.
func checksum() -> int:
	return FightMath.check_number(save())

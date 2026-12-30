class_name PntMoves
extends RefCounted
## Which pose a painted person has in this step. Standing, walking, running, jumping, rolling are reckoned smooth; blows go through their drawn poses
## (wind, hit, end) with anticipation, overshoot and settling. Knows no screen.
##   var m := PntMoves.new(figure);  var p := m.step(state, {"steps": 8, "facing": 1.0})        state: ActHero.state() and its relatives
##   m.face, m.smear (0 no, else how far through the stroke), m.blow

const SENTENCE: int = 150                  # steps from one sentence to the next, the rest after it included
const HABIT: int = 620                     # steps from one time to the next in which he does what only he does while he waits: pose "habit"
const STRIDE: float = 2.05                 # body heights in one round of the run (two steps); the ground decides how fast it turns
const REACH: float = 0.50                  # body heights a foot stays on the ground while running
const WALK_STRIDE: float = 0.92
const BREATH: int = 170                    # steps
const KNEE: float = 40.0                   # steps from one giving way of the knees to the next, while he is dizzy
const CATCH: int = 24                      # steps in which he catches himself on a foot after a hit in the air
const MILL: String = "wheel"                    # in this blow she stays with her face to the foe and the oar goes round her head, once for every hit
const ROUNDS: Dictionary = {"wheel": 0.0, "whirl": 360.0, "undertow": 360.0}      # degrees she turns round herself while it hits
const HELD: Array[String] = ["stone"]      # its contact pose holds until the ground comes
## picture words of a blow -> its poses, for actors who have no list of blows
const CLIPS: Dictionary = {"sword_1": "reed_1", "sword_2": "reed_2", "sword_3": "reed_3", "sword_final": "ferry", "sword_up": "rise", "sword_air": "wing_1", "sword_air_2": "wing_2",
	"sword_air_3": "wing_3", "sword_down": "stone", "sweep": "undertow", "spin": "spin"}
const SOFT: Dictionary = {"hurt": 3, "blow": 0, "roll": 5, "jump": 5, "land": 7, "ko": 5, "launched": 5}      # steps in which one move melts into the next; else:
const SOFT_USUAL: int = 9
const SOFT_ROUND: int = 26                 # and this many to bring the weapon round again
const TURN_STEPS: int = 8
const IDLE_PLAYS: Array[String] = ["stretch", "mote", "oar"]      # what she does after ten quiet seconds, one after the other
const IDLE_PLAY: int = 600                 # steps
const SOFT_ACT: int = 16                   # steps in which an act goes over into the next thing
const TWIRL: int = 26                      # steps of the second jump, once round
const HEEL: int = 11                       # steps round on the heel
const STAGGERS: int = 26                   # steps from the broken guard to where he only sways
const CHILD_STRIDE: float = 1.45           # body heights in one round of a child's run
const HURT_LOW: float = 0.56
const SPIN_WIND: int = 5                   # steps down into the spin, when nobody says how long its wind-up is
const SPIN_DRIVE: int = 4                  # so many of a longer wind-up go into the first strike
const SPIN_TURN: float = 27.0              # degrees a step
const TO_US: float = 13.0                  # degrees his face is turned further to who looks on, while he stands or gathers himself for a blow
const LONG_WARNING: int = 24               # steps; a longer one creeps on and trembles before it breaks loose
const TREMBLE: int = 8                     # steps before that in which he trembles
const SPRING: Vector2 = Vector2(5, 9)      # steps she is one long line after leaving the ground, and steps until her legs are drawn up
const AIR: Array[String] = ["jump", "apex", "fall", "wall_slide", "climb"]
const TRAILS: Array[String] = ["run", "dash", "backdash"]                        # in these the weapon hangs behind him, and it stays there for a while
const QUIET: int = 26                      # quiet steps until he brings it round before him again
const HARD: int = 24                       # steps of falling after which a landing is the heaviest there is

static var _books: Dictionary = {}

var touch: PntTouch = PntTouch.new()       # edges and walls
var _edge: Vector2 = Vector2.INF           # the corner he climbs over, from his feet; INF: nobody says it
var _half: float = PntTouch.DRAWN.x        # how far ahead a wall is that he touches
var _hits: int = 1                         # of the blow he is in
var _air: bool = false                     # there is no floor under him
var _aloft: float = 0.0                    # how much a hit found him in the air
var _caught: int = -1                      # steps since he caught himself on the floor after that

var fig: PntFigure
var book: Dictionary = {}
var problems: Array[String] = []
var now: PackedFloat32Array
var face: String = "calm"
var smear: float = 0.0
var blow: String = ""
var clip: String = ""
var calm: bool = false                     # less sway, no trembling
var life: int = 0                          # steps he has been there: breath
var beats: PntBeats = PntBeats.new()       # landing and brake, and the weight of the weapon
var behind: bool = false                   # the weapon is on his shoulder or trails, else it points ahead
var _from: PackedFloat32Array
var _off: PackedFloat32Array
var _off_left: int = 0
var _off_long: int = 1
var _runs_out: bool = false                # what melts is the end of a spin
var act: String = ""                       # what he does besides fighting: PntSkin.play()
var thing: String = ""                     # what he has in his hands while he does it
var act_t: int = 0
var weary: float = 0.0                     # 0 fresh, 1: a last stand
var twirl: int = -1                        # step of the second jump, -1 none
var plays: bool = true                     # false: no idle play by itself
var _act_from: PackedFloat32Array
var _soft_out: int = SOFT_ACT
var _melt_out: bool = false                # an act is over: what it left goes over into what he does now
var _next_play: int = IDLE_PLAY
var _last_play: int = -1
var _heel: int = -1
var hurt_way: float = -1.0                 # the last blow pushed him: back -1, ahead 1; and how high it met him, 0 feet to 1 crown
var hurt_high: float = 0.8
var _spin_wind: int = 0                    # steps of its wind-up as the actor counts them, 0: he does not say
var _in: int = 0                           # steps in this move
var _facing: float = 0.0
var _phase: String = ""
var _quiet: int = 0
var _fell: int = 0                         # steps he has been falling
var _ran: int = 0
var _thrown: int = 0
static var _count: int = 0                 # two of a kind don't breathe together


## Poses of the kit for what he holds, and over them  poses.txt  in his own folder.
func _init(of: PntFigure) -> void:
	fig = of
	var holds: String = of.marks.get("holds", "oar" if of.id.has("weapon") else "none")
	var key := of.folder + holds
	if not _books.has(key):
		var b := {}
		var here := (get_script() as Script).resource_path.get_base_dir()
		for file: String in [here + "/poses/hero.txt", here + "/poses/%s.txt" % holds, of.folder.path_join("poses.txt")]:
			if FileAccess.file_exists(file):
				PntPose.read(FileAccess.get_file_as_string(file), problems, b)
		_books[key] = b
	book = _books[key]
	life = (hash(of.folder) + _count * 37) % BREATH
	_count += 1
	now = get_pose("stand")
	_from = now
	_off = now


static func forget() -> void:
	_books.clear()


func get_pose(name: String) -> PackedFloat32Array:
	return book[name].p.duplicate() if book.has(name) else PntPose.rest()


func has(name: String) -> bool:
	return book.has(name)


## He does an act of his pose files, name.1, name.2 ... ; "" ends it. It ends by itself when he fights, jumps or is hit. False: he does not know it.
func play(name: String) -> bool:
	if name != "" and not has(name + ".1"):
		return false
	if act != "" or name != "":
		_act_from = now
		if name == "":
			_melt_out = true
	act = name
	act_t = 0
	thing = book[name + ".1"]["with"] if name != "" else ""
	return true


## The second jump in the air: once round.
func jump_again() -> void:
	if has("twist"):
		twirl = 0
		_melt_out = true
		_soft_out = 5


## All acts he knows.
func acts() -> Array[String]:
	var out: Array[String] = []
	for name: String in book:
		if name.ends_with(".1") and not has(name.trim_suffix(".1") + ".hit"):
			out.append(name.trim_suffix(".1"))
	return out


## The act laid over what he does. moves: he walks, so legs and hips stay his own.
func _act(p: PackedFloat32Array, walks: bool, running: bool) -> PackedFloat32Array:
	if running:
		act_t += 1
	var i := 1
	var from := _act_from
	var t := act_t
	while has("%s.%d" % [act, i]):
		var one: Dictionary = book["%s.%d" % [act, i]]
		var to: PackedFloat32Array = one.p.duplicate()
		var goes: int = maxi(one.steps, 1)
		if t <= goes or one.hold < 0 or t <= goes + one.hold:
			var a := from.duplicate()
			PntPose.unwind(a, to)
			var u := minf(t / float(goes), 1.0)
			var q := PntPose.mix(a, to, _ease(u))
			var k := 0.5 - 0.5 * cos(TAU * life / (BREATH if act != "breath" else 34))
			q[PntPose.CRUNCH] -= (3.0 if act != "breath" else 9.0) * k * u
			q[PntPose.HAND_R + 1] += 0.006 * k * u
			if act == "afraid" and not calm:          # small and quick: he trembles
				q[PntPose.HAND_R + 1] += 0.0035 * sin(life * 1.25) * u
				q[PntPose.HAND_L + 1] += 0.0035 * sin(life * 1.25 + 1.3) * u
				q[PntPose.HIPS] -= 0.008 * k * u
			face = one.face
			thing = one["with"] if u > 0.5 or i == 1 else thing
			if walks:
				for n: int in PntPose.size:
					if n < PntPose.TWIST or n >= PntPose.FOOT_R:
						q[n] = p[n]
				q[PntPose.LEAN] = p[PntPose.LEAN] + to[PntPose.LEAN] * 0.5 * u
			return q
		t -= goes + int(one.hold)
		from = to
		i += 1
	act = ""
	thing = ""
	_melt_out = true
	return p


## The poses of this blow, or "" when it is none.
func blow_of(state: Dictionary) -> String:
	var a: String = state.get("attack", "")
	if has(a + ".hit"):
		return a
	if state.get("phase", "") in ["startup", "active", "recovery"]:
		if state.clip in ["land", "jump", "apex", "fall", "roll", "dash", "backdash", "block_high"]:
			return ""
		if has("blow.hit"):
			return "blow"
		return CLIPS.get(state.clip, "reed_1")
	return ""


## how: steps = length of this phase, facing, spin = steps of the spin or -1, over = its end is shown, went = body heights a step ahead
func step(state: Dictionary, how: Dictionary = {}, running: bool = true) -> PackedFloat32Array:
	var facing: float = how.get("facing", state.get("facing", 1))
	if running:
		life += 1
		_in += 1
	var name := blow_of(state)
	var c: String = state.clip
	var phase: String = state.get("phase", "")
	if int(how.get("spin", -1)) >= 0:
		name = "spin"
		phase = "loop"
	elif how.get("over", false):
		name = "spin"
		phase = "over"
	if name != "":
		c = "blow"
	var turned := _facing != 0.0 and facing != _facing
	if turned:
		now = PntPose.mirrored(now)
		_from = PntPose.mirrored(_from)
	_facing = facing
	_before(c, name, facing, turned, running)
	var let_go := phase == "over" and _phase == "loop" and blow == "spin"
	var fresh := c != clip or name != blow or (name != "" and phase == "startup" and _phase in ["active", "recovery"])
	if fresh:
		_from = now
		_in = 0
	clip = c
	blow = name
	_phase = phase
	smear = 0.0
	face = "calm"
	_spin_wind = int(how.get("wind", 0))
	_hits = int(how.get("hits", 1))
	_edge = how.get("edge", Vector2.INF)
	_half = float(how.get("wall", PntTouch.DRAWN.x))
	_air = how.get("air", false)
	if running and name == "":
		if c in ["hurt", "hit_mid"] and _air:
			_aloft = minf(_aloft + 0.25, 1.0)
			_caught = -1
		elif _aloft > 0.0 and not _air and _caught < 0 and not c in AIR:
			_caught = 0
			_aloft = 0.0
		elif c in AIR or c in ["ko", "launched"]:
			_aloft = 0.0
	if _caught >= 0:
		_caught = _caught + (1 if running else 0) if _caught < CATCH and name == "" and c in ["hurt", "hit_mid", "idle", "aim_f"] else -1
	var goal := _blow(name, phase, state.t, int(how.get("steps", 8)), int(how.get("spin", -1))) if name != "" else _go(c, state.t, how)
	if _caught >= 0 and has("caught"):            # hit in the air and down again: one foot catches him, a step back
		var on := _ease(minf(_caught / 4.0, 1.0)) * (1.0 - _ease(clampf((_caught - 9.0) / (CATCH - 9.0), 0.0, 1.0)))
		goal = PntPose.mix(goal, get_pose("caught"), on)
	if act != "":
		if name != "" or not c in ["idle", "talk", "aim_f", "walk", "walk_f"] or c != "idle" and act in ["sit", "pick", "drink", "win", "breath"]:
			act = ""
			thing = ""
			_melt_out = true
		else:
			goal = _act(goal, c.begins_with("walk"), running)
			fresh = fresh and act == ""
	if _melt_out and not fresh:
		_melt_out = false
		_melt(goal, _soft_out)
	_melt_out = false
	_soft_out = SOFT_ACT
	if (fresh or turned) and not (name != "" and phase in ["startup", "loop"] and fresh):
		var soft: int = SOFT.get(c, SOFT_USUAL)
		if turned:
			soft = maxi(soft, TURN_STEPS)
		_melt(goal, soft)
	elif let_go:                                  # out of the spin: the same way round, slower and slower, until she looks ahead
		var left := fposmod(now[PntPose.ROUND], 360.0)
		_melt(goal, clampi(roundi(2.0 * left / SPIN_TURN), 9, 16))
		_off[PntPose.ROUND] = left
		_runs_out = true
	elif fresh:
		_off_left = 0
	if _off_left <= 0 or name != "spin":
		_runs_out = false
	if _off_left > 0:
		if running:
			_off_left -= 1
		var k := float(_off_left) / _off_long
		if _runs_out:
			goal[PntPose.ROUND] += _off[PntPose.ROUND] * (k * k)
			goal[PntPose.FOOT_R + 1] += 0.06 * sin(PI * k)
		k = k * k * (3.0 - 2.0 * k)
		for i in PntPose.size:
			if _runs_out and i == PntPose.ROUND:
				continue
			goal[i] += _off[i] * (k if i < PntPose.FOOT_R or i > PntPose.FOOT_L + 4 or not c in ["run", "walk", "walk_f"] else k * k * k)      # feet find the ground sooner
	if not c in AIR:                              # what goes over its goal does not go through the floor
		for k: int in [PntPose.FOOT_R + 1, PntPose.FOOT_L + 1]:
			goal[k] = maxf(goal[k], 0.0)
	now = goal
	if name != "":
		beats.drop()
		beats.struck(now)
	else:
		beats.lay(now, c in TRAILS or c in AIR or c == "roll", not c in TRAILS and not c in AIR and c != "roll" and not c.begins_with("walk"), running)
		if fig.id.has("weapon"):
			beats.carry(now, PntBeats.TURN_ROLL if c == "roll" else (PntBeats.TURN_LAZY if _quiet > QUIET else PntBeats.TURN), turned, running)
	return now


## What this step begins or ends besides the move itself: landings, the brake, and where the weapon is carried.
func _before(c: String, name: String, _way: float, turned: bool, running: bool) -> void:
	var air := c in AIR
	var landed := clip in AIR and clip != "climb" and not air and name == "" and not c in ["roll", "hurt", "hit_mid", "ko"]
	if landed:
		var hard := clampf(0.42 + float(_fell) / HARD * 0.58, 0.42, 1.0)
		if c == "run":
			hard *= 0.45
		beats.begin(get_pose("land"), hard, Vector3i(3, roundi(5.0 * hard), roundi(8.0 + 6.0 * hard)))
	elif clip == "run" and c == "run" and turned and _ran > 14 and has("heel"):
		_heel = 0
	elif clip == "run" and _ran > 14 and not turned and name == "" and c in ["idle", "crouch"] and has("brake"):
		beats.begin(get_pose("brake"), 1.0, Vector3i(3, 4, 13))
	if running:
		_fell = _fell + 1 if c == "fall" else (_fell if air and c != "jump" else 0)
		_ran = _ran + 1 if c == "run" and not turned else 0
		_quiet = _quiet + 1 if c in ["idle", "aim_f"] and not beats.plays() else 0
		if twirl >= 0:
			twirl += 1
			if twirl > TWIRL or not air:
				twirl = -1
				_melt_out = air
				_soft_out = 10
		_heel = _heel + 1 if _heel >= 0 and _heel < HEEL and c == "run" else -1
		if _quiet == 0:
			_next_play = IDLE_PLAY
		elif _quiet == _next_play and act == "" and plays and has(IDLE_PLAYS[0] + ".1"):
			play(IDLE_PLAYS[(life / 7) % IDLE_PLAYS.size()] if _last_play < 0 else IDLE_PLAYS[(_last_play + 1) % IDLE_PLAYS.size()])
			_last_play = IDLE_PLAYS.find(act)
			_next_play += IDLE_PLAY
		_thrown = _thrown if c == "ko" else 0
	if c in TRAILS or c.begins_with("walk") and has("walk"):
		behind = true
	elif behind and _quiet == QUIET + 1:
		behind = false
		_from = now
		_melt(PntPose.mix(now, _idle(), 1.0), SOFT_ROUND)


## What he does now goes over into the next thing in so many steps.
func _melt(goal: PackedFloat32Array, soft: int) -> void:
	var was := now.duplicate()
	PntPose.unwind(was, goal)
	for i in PntPose.size:
		_off[i] = was[i] - goal[i]
	_off_left = soft
	_off_long = maxi(soft, 1)


static func _ease(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)


## The way of a blow between two poses, for the painter of the smear: 0 wind-up, 1 contact, 2 end.
func way(name: String, u: float) -> PackedFloat32Array:
	var a := wind(name)
	var b := get_pose(name + ".hit")
	if u <= 1.0:
		if has(name + ".mid"):                     # a drawing between the two, at 0.5: the body leads, the weapon comes after it
			var mid := get_pose(name + ".mid")
			return PntPose.glide(a, a, mid, b, u * 2.0) if u < 0.5 else PntPose.glide(a, mid, b, b, u * 2.0 - 1.0)
		return PntPose.mix(a, b, u)
	if name == MILL:
		return _mill(b, get_pose(name + ".end"), (u - 1.0) * _hits)
	var p := PntPose.mix(b, get_pose(name + ".end"), u - 1.0)
	p[PntPose.ROUND] += float(ROUNDS.get(name, 0.0)) * (u - 1.0)
	return p


## The oar goes round her head on a leaning ring: low and flat before her at every hit, high over her head behind it. At each hit another foot is ahead.
## at: how many hits are over. After the last one it runs out into its end.
func _mill(hit: PackedFloat32Array, end: PackedFloat32Array, at: float) -> PackedFloat32Array:
	var nth := floori(at + 0.0001)
	var f := clampf(at - nth, 0.0, 1.0)
	var last := nth >= _hits - 1
	var p := hit.duplicate()
	if last:
		p = PntPose.mix(hit, end, 1.0 - pow(1.0 - f, 2.0))
	else:
		var a := TAU * f
		var back := 0.5 - 0.5 * cos(a)
		p[PntPose.DEEP] = hit[PntPose.DEEP] - 360.0 * f
		p[PntPose.AIM] = lerpf(hit[PntPose.AIM], -44.0, back)
		p[PntPose.HAND_R] = lerpf(hit[PntPose.HAND_R], -0.02, back)
		p[PntPose.HAND_R + 1] = lerpf(hit[PntPose.HAND_R + 1], 0.30, back)
		p[PntPose.HAND_R + 2] = hit[PntPose.HAND_R + 2] + 0.03 * back - 0.06 * sin(a)
		p[PntPose.ELBOW_R + 1] = lerpf(hit[PntPose.ELBOW_R + 1], 0.2, back)
		p[PntPose.TWIST] += 34.0 * sin(a)
		p[PntPose.YAW] += 14.0 * sin(a)
		p[PntPose.LEAN] = lerpf(hit[PntPose.LEAN], -4.0, back)
		p[PntPose.HIPS + 1] += 0.020 * back
		p[PntPose.HIPS] -= 0.03 * back
	# she steps round: first the foot that was ahead goes back, then the other comes to the front
	var over := nth % 2 == 1
	for one: Array in [[PntPose.FOOT_R, over], [PntPose.FOOT_L, not over]]:
		var i: int = one[0]
		var ahead: float = maxf(hit[PntPose.FOOT_R], hit[PntPose.FOOT_L])
		var behind_: float = minf(hit[PntPose.FOOT_R], hit[PntPose.FOOT_L])
		var from := behind_ if one[1] else ahead
		var to := ahead if one[1] else behind_
		var turned := (nth % 2 == 1) if i == PntPose.FOOT_R else (nth % 2 == 0)
		var u := clampf(f * 2.0 if not one[1] else f * 2.0 - 1.0, 0.0, 1.0)
		if last:
			to = end[i]
		p[i] = lerpf(from, to, _ease(u))
		p[i + 1] = (0.07 if absf(to - from) > 0.05 else 0.0) * sin(PI * u)
		p[i + 3] = lerpf(30.0 if not turned else 0.0, 0.0 if one[1] else 30.0, u)
	return p


## The wind-up as it is seen, with his face turned to us.
func wind(name: String) -> PackedFloat32Array:
	var p := get_pose(name + ".wind")
	if p[PntPose.LOOK] < 60.0:
		p[PntPose.LOOK] = minf(p[PntPose.LOOK] + TO_US, 60.0)
	return p


## True: in this part of the blow the weapon goes round on our side or behind him, not up or down.
func sweeps(name: String, after: bool) -> bool:
	var a := get_pose(name + (".hit" if after else ".wind"))
	var b := get_pose(name + (".end" if after else ".hit"))
	return absf(b[PntPose.DEEP] - a[PntPose.DEEP]) > 90.0


func _blow(name: String, phase: String, t: float, steps: int, spin: int) -> PackedFloat32Array:
	face = book[name + ".hit"].face
	match phase:
		"startup":
			var strike := clampf(steps * (0.36 if not has(name + ".mid") else 0.6), 1.1, 5.0 if has(name + ".mid") else 4.0)
			var i := t * steps
			var ready := steps - strike
			var long := steps > LONG_WARNING
			if i <= ready:
				var w := wind(name)
				face = book[name + ".wind"].face
				var from := _from.duplicate()
				PntPose.unwind(from, w)
				var u := i / maxf(ready, 0.5)
				var quick := 1.0 - pow(1.0 - minf(u / (0.45 if long else 0.6), 1.0), 2.2)
				var p := PntPose.mix(from, w, quick + 0.07 * maxf(u - 0.6, 0.0) / 0.4)      # it creeps on: nobody stands quite still before a blow
				if long:                                                                    # pulled back a little further, then he trembles
					p[PntPose.HAND_R] -= 0.030 * smoothstep(0.4, 1.0, u)
					p[PntPose.LEAN] -= 3.0 * smoothstep(0.4, 1.0, u)
					var last := clampf(1.0 - (ready - i) / TREMBLE, 0.0, 1.0)
					if last > 0.0 and not calm:
						p[PntPose.HAND_R + 1] += sin(_in * 2.3) * 0.011 * last
						p[PntPose.LEAN] += sin(_in * 1.9) * 1.6 * last
				return p
			var k := clampf((i - ready) / strike, 0.0, 1.0)
			smear = maxf(pow(k, 1.35 if not has(name + ".mid") else 0.95), 0.05)
			var on := _stretched(way(name, smear), 0.30 * sin(PI * minf(smear * 0.9, 1.0)))
			if long:                                      # the raised foot comes down first, then the blow goes over it
				var feet := PntPose.mix(wind(name), get_pose(name + ".hit"), minf(k * 2.0, 1.0))
				for n in range(PntPose.FOOT_R, PntPose.FOOT_L + 5):
					on[n] = feet[n]
			return on
		"active":
			if name in HELD:
				var h := get_pose(name + ".hit")
				h[PntPose.FOOT_R] += sin(_in * 0.7) * 0.01
				return h
			var s := t * maxi(steps - 1, 1)
			var u := (t * (steps - 1.0) / steps if name == MILL else t) if ROUNDS.has(name) else 1.0 - pow(1.0 - minf(s / minf(maxf(steps - 1, 1), 5.0), 1.0), 2.4)
			if s < 2.6 or ROUNDS.has(name) and t < 1.0:
				smear = 1.0 + u
			return _stretched(way(name, 1.0 + u), 0.12 if s > 0.0 and s < 1.6 else 0.0)
		"recovery":
			var hit := get_pose(name + ".hit")
			var end := get_pose(name + ".end")
			if name in HELD:
				hit = end
			face = book[name + ".end"].face if t < 0.6 else "calm"
			var over := 1.0 + 0.10 * sin(minf(t / 0.36, 1.0) * PI)
			var p := PntPose.mix(hit, end, over)
			if t < 0.2:                               # the weapon goes on where it is nearer: over the shoulder or before him
				behind = PntPose.way(end[PntPose.AIM], end[PntPose.DEEP]).x < 0.05 and has("carry")
			var guard := _idle()
			PntPose.unwind(p, guard)
			return PntPose.mix(p, guard, _ease(clampf((t - 0.34) / 0.66, 0.0, 1.0)))
		"over":
			var end := get_pose("spin.end")
			face = "glad"
			var guard := _idle()
			PntPose.unwind(end, guard)
			return PntPose.mix(end, guard, _ease(clampf((t - 0.4) / 0.6, 0.0, 1.0)))
	# the spin: down into it, then round and round on the ball of one foot
	var wind := get_pose("spin.wind")
	var gathers := maxi(_spin_wind - SPIN_DRIVE + 1, 2) if _spin_wind > 0 else SPIN_WIND
	var drives := _spin_wind + 1 - gathers if _spin_wind > 0 else 6
	if spin < gathers:
		var from := _from.duplicate()
		PntPose.unwind(from, wind)
		return PntPose.mix(from, wind, 1.0 - pow(1.0 - (spin + 1) / float(gathers), 2.0))
	var r := spin - gathers
	var into := minf(r / float(maxi(drives, 1)), 1.0)
	var p := PntPose.mix(wind, get_pose("spin.hit"), _ease(into))
	p[PntPose.ROUND] = -(r * SPIN_TURN * minf(0.5 + r / 24.0, 1.0))
	p[PntPose.FOOT_R + 1] += 0.05 * sin(PI * into)
	p[PntPose.HIPS + 1] += 0.012 * sin(r * 0.5)
	p[PntPose.HAND_R + 1] += 0.05 * sin(r * 0.19)
	p[PntPose.AIM] += 9.0 * sin(r * 0.19 + 0.7)
	if into >= 0.5:
		smear = 1.5
	return p


## True: in this step the picture changes so much that the drawing before it stays a moment longer, laid in with a dry brush.
func leaves_ghost() -> bool:
	return has(blow + ".mid") and smear > 0.10 and smear <= 1.0


## True: both feet have to do with the floor and he does not walk, so a foot that stands has to stay where it is (PntFeet).
func stands() -> bool:
	if blow != "":
		return not ROUNDS.has(blow) and blow != "spin" and not blow in HELD
	return clip in ["idle", "talk", "land", "crouch", "hurt", "hit_mid", "dizzy", "block_high", "parry", "aim_f", "crouch_aim"]


func _stretched(p: PackedFloat32Array, by: float) -> PackedFloat32Array:
	p[PntPose.LONG] += by
	return p


func _idle() -> PackedFloat32Array:
	var k := 0.5 - 0.5 * cos(TAU * life / BREATH)
	var on := "carry" if behind and has("carry") else "stand"
	var p := get_pose(on)
	var other := get_pose("stand_b") if on == "stand" else p.duplicate()
	if on == "carry":
		other[PntPose.BEND] += 3.0
		other[PntPose.HAND_R + 1] -= 0.012
	p = PntPose.mix(p, other, k)
	var still := 0.4 if calm else 1.0
	p[PntPose.AIM] += 1.2 * sin(TAU * life / BREATH - 0.9)
	p[PntPose.CRUNCH] -= 4.0 * k * still          # the chest fills
	p[PntPose.HIPS + 1] += 0.004 * k * still
	# now and then the weight goes to the other leg, and once in a while he looks aside
	var lean := smoothstep(-0.25, 0.25, sin(TAU * life / 420.0)) * 2.0 - 1.0
	p[PntPose.HIPS] += 0.013 * lean * still
	p[PntPose.SIDE] += 2.6 * lean * still
	p[PntPose.TIP] -= 2.2 * lean * still
	p[PntPose.TILT] += 2.0 * lean * still
	var aside := fposmod(life + 130.0, 640.0)
	var far := smoothstep(0.0, 14.0, aside) * (1.0 - smoothstep(64.0, 86.0, aside)) if aside < 90.0 else 0.0
	p[PntPose.LOOK] += TO_US + (5.0 * sin(life * 0.011) + 30.0 * far) * still
	p[PntPose.NOD] -= 4.0 * far * still
	if weary > 0.0 and has("weary"):              # the last stand: low, breathing hard, and it trembles in his hands
		var hard := 0.5 - 0.5 * cos(TAU * life / 46.0)
		var w := get_pose("weary")
		w[PntPose.CRUNCH] -= 7.0 * hard
		w[PntPose.HIPS + 1] += 0.008 * hard
		if not calm:
			w[PntPose.HAND_R + 1] += 0.004 * sin(life * 1.3)
		p = PntPose.mix(p, w, weary)
		face = "hurt" if hard > 0.5 else "angry"
	if has("habit") and on == "stand" and clip == "idle":
		var h := fposmod(life + 200.0, HABIT)
		var does := _ease(clampf(h / 26.0, 0.0, 1.0)) * (1.0 - _ease(clampf((h - 130.0) / 30.0, 0.0, 1.0)))
		var own := get_pose("habit")
		own[PntPose.HAND_R + 1] += 0.012 * sin(h * 0.17)
		p = PntPose.mix(p, own, does)
	return p


func _go(c: String, t: float, how: Dictionary) -> PackedFloat32Array:
	if twirl >= 0 and c in ["jump", "apex", "fall"]:
		return _twirl()
	match c:
		"idle", "aim_f", "crouch_aim", "aim_up", "aim_down": return _idle()
		"talk": return _talk()
		"run": return _run(t)
		"walk", "walk_f", "walk_b": return _walk(t)
		"dash", "backdash":
			var p := _run(0.30 if c == "dash" else 0.62)
			p[PntPose.LEAN] += 14.0 if c == "dash" else -34.0
			p[PntPose.HIPS + 1] -= 0.05
			face = "effort"
			return p
		"jump":
			var up := PntPose.mix(get_pose("jump"), get_pose("apex"), t * t * 0.8)
			if has("spring"):
				up = PntPose.mix(get_pose("spring"), up, _ease(clampf((_in - SPRING.x) / SPRING.y, 0.0, 1.0)))
			return _held(up, 24.0 + 10.0 * t)
		"apex": return _held(PntPose.mix(get_pose("apex"), get_pose("fall"), maxf(t - 0.5, 0.0) * 0.6), 40.0)
		"fall":
			var p := PntPose.mix(get_pose("apex"), get_pose("fall"), _ease(minf(_in / 12.0, 1.0)))
			p[PntPose.HAND_L + 1] += 0.015 * sin(life * 0.45)
			return _held(p, 40.0 + 16.0 * minf(_in / 18.0, 1.0))
		"land":
			if beats.plays():                         # it does the crouch, and longer than this clip lasts
				return _idle()
			return PntPose.mix(_held(get_pose("land"), 8.0), _idle(), _ease(clampf((t - 0.15) / 0.85, 0.0, 1.0)))
		"crouch": return _held(get_pose("land"), 8.0)
		"roll":
			face = "effort"
			return _roll(t)
		"hurt", "hit_mid", "hit_high", "hit_low":
			face = "hurt"
			var p := PntPose.mix(get_pose(_hurt()), get_pose("hurt_b"), _ease(clampf((t - 0.15) / 0.5, 0.0, 1.0)))
			if hurt_way > 0.0 and has("hurt_back"):   # thrown ahead from behind: the head stays behind for five steps, then one big step catches him
				p = PntPose.mix(get_pose("hurt_back"), get_pose("hurt_back_b"), _ease(clampf((t - 0.22) / 0.36, 0.0, 1.0)))
				p[PntPose.FOOT_R + 1] += 0.10 * sin(PI * clampf((t - 0.20) / 0.36, 0.0, 1.0))
			if _aloft > 0.0 and has("hurt_air"):      # no floor under him: the feet stay behind, he trails after his own chest
				var q := get_pose("hurt_air")
				q[PntPose.HAND_L + 1] += 0.03 * sin(_in * 0.5)
				q[PntPose.FOOT_L] += 0.03 * sin(_in * 0.35)
				if _hurt() != "hurt":                 # low or from behind: only the legs fly, the chest keeps its own answer
					for i in PntPose.FOOT_R:
						q[i] = p[i] if i < PntPose.HIPS or i > PntPose.HIPS + 2 else q[i]
				return PntPose.mix(PntPose.mix(p, q, _ease(_aloft)), get_pose("fall"), _ease(clampf((t - 0.66) / 0.34, 0.0, 1.0)))
			return PntPose.mix(_held(p, 58.0 - 26.0 * t), _idle(), _ease(clampf((t - 0.65) / 0.35, 0.0, 1.0)))
		"launched":
			face = "hurt"
			var p := get_pose("hurt")
			p[PntPose.LEAN] = -52.0 - 34.0 * t
			p[PntPose.FOOT_R] = 0.26
			p[PntPose.FOOT_R + 1] = 0.36
			p[PntPose.FOOT_L] = 0.38
			p[PntPose.FOOT_L + 1] = 0.22 + 0.05 * sin(life * 0.3)
			p[PntPose.HAND_R] = 0.0
			p[PntPose.HAND_R + 1] = 0.24
			p[PntPose.HAND_L + 1] = 0.26
			p[PntPose.AIM] = 70.0 + 18.0 * sin(life * 0.21)
			return p
		"knockdown":
			face = "hurt"
			return get_pose("lies")
		"ko":
			face = "hurt" if t < 0.7 else "sleep"
			if how.get("air", false):                 # thrown: it is over before he is down
				_thrown = 1
				return _go("launched", minf(_in / 20.0, 1.0), how)
			if _thrown > 0:                           # down on his back, once up again, and still
				_thrown += 1
				var up := 0.55 * sin(PI * minf((_thrown - 1) / 13.0, 1.0)) if _thrown > 3 else 0.0
				var q := PntPose.mix(_go("launched", 1.0, how), get_pose("lies"), _ease(minf(_thrown / 9.0, 1.0)))
				q[PntPose.HIPS + 1] += 0.11 * up
				q[PntPose.REST] = 1.0 - up
				return q
			if t < 0.35:
				return PntPose.mix(get_pose("hurt"), get_pose("knees"), _ease(t / 0.35))
			return PntPose.mix(get_pose("knees"), get_pose("lies"), _ease(clampf((t - 0.45) / 0.4, 0.0, 1.0)))
		"dizzy":
			face = "worried"
			var p := PntPose.mix(get_pose("hurt_b"), get_pose("knees"), 0.25)
			if _in < STAGGERS and has("stagger"):      # his guard is gone: thrown back with open arms, one step, then his knees give way
				var k := 1.0 - _ease(clampf((_in - 10.0) / (STAGGERS - 10.0), 0.0, 1.0))
				p = PntPose.mix(p, get_pose("stagger"), k)
				p[PntPose.HAND_L + 1] += 0.03 * sin(_in * 0.8) * k
				face = "surprised"
			var still := 0.4 if calm else 1.0
			var a := life * 0.105                     # head and hips go round against each other
			p[PntPose.LEAN] += 9.0 * cos(a) * still
			p[PntPose.HIPS] -= 0.045 * cos(a) * still
			p[PntPose.SIDE] += 7.0 * sin(a) * still
			p[PntPose.TIP] -= 9.0 * sin(a) * still
			p[PntPose.TILT] += 24.0 * sin(a) * still
			p[PntPose.NOD] += 15.0 * cos(a) * still + 6.0
			var weak := fposmod(_in, KNEE)            # and every 40 steps a knee gives way
			var gives := smoothstep(26.0, 31.0, weak) * (1.0 - smoothstep(32.0, KNEE, weak))
			p[PntPose.HIPS + 1] -= 0.10 * gives
			p[PntPose.SIDE] += 9.0 * gives
			p[PntPose.BEND] += 10.0 * gives
			return touch.crutch(self, p) if fig.id.has("weapon") and _in >= STAGGERS - 8 else p
		"block_high", "parry":
			var p := get_pose("stand")
			p[PntPose.HAND_R] = 0.20
			p[PntPose.HAND_R + 1] = 0.0
			p[PntPose.AIM] = 104.0
			p[PntPose.HIPS + 1] -= 0.03
			face = "effort"
			return p
		"wall_slide":
			if not has("wall_slide"):
				return get_pose("fall")
			face = "effort"
			return touch.wall(self, _half)
		"climb":
			if not has("hang"):
				return get_pose("fall")
			face = "effort"
			return touch.climb(self, t, _edge if _edge != Vector2.INF else Vector2(PntTouch.DRAWN.x * (1.0 - 2.0 * maxf(t * 2.0 - 1.0, 0.0)), 1.0 - minf(t * 2.0, 1.0)))
	return _idle()


## The second jump: she draws herself together round the oar, goes once round, and opens again.
func _twirl() -> PackedFloat32Array:
	var u := twirl / float(TWIRL)
	face = "effort" if u < 0.6 else "glad"
	var p := PntPose.mix(get_pose("spring" if u < 0.25 else "twist"), get_pose("twist"), _ease(minf(u / 0.25, 1.0)))
	if u > 0.62:
		p = PntPose.mix(get_pose("twist"), get_pose("open"), _ease((u - 0.62) / 0.38))
	p[PntPose.ROUND] = -360.0 * _ease(clampf(u / 0.86, 0.0, 1.0))
	return p


## Which picture a blow gives him: folded over it, thrown ahead by one from behind, or back.
func _hurt() -> String:
	if hurt_way > 0.0 and has("hurt_back"):
		return "hurt_back"
	return "hurt_low" if hurt_high < HURT_LOW and has("hurt_low") else "hurt"


## Air, roll and hurt know the weapon behind him; who had it before him keeps it there, at this angle.
func _held(p: PackedFloat32Array, aim: float) -> PackedFloat32Array:
	if behind or not fig.id.has("weapon"):
		return p
	p[PntPose.AIM] = aim
	p[PntPose.DEEP] = 14.0
	p[PntPose.HAND_R] = maxf(p[PntPose.HAND_R], 0.09)
	p[PntPose.HAND_R + 1] = clampf(p[PntPose.HAND_R + 1], -0.18, -0.06)
	return p


## Over the shoulder: hand down, back on the floor, up over one foot. The weapon keeps lying in the world while he turns.
func _roll(t: float) -> PackedFloat32Array:
	var at: Array = [[0.0, "roll_in", 0.0], [0.16, "roll_in", 52.0], [0.44, "tuck", 178.0], [0.70, "tuck", 292.0], [0.86, "roll_out", 352.0], [1.0, "roll_out", 360.0]]
	var i := 0
	while i < at.size() - 2 and t > float(at[i + 1][0]):
		i += 1
	var u := clampf((t - float(at[i][0])) / (float(at[i + 1][0]) - float(at[i][0])), 0.0, 1.0)
	var p := PntPose.mix(get_pose(at[i][1]), get_pose(at[i + 1][1]), _ease(u))
	p[PntPose.TUMBLE] = lerpf(at[i][2], at[i + 1][2], u)
	p[PntPose.REST] = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.90, 1.0, t))
	p[PntPose.AIM] = (182.0 if behind else -2.0) + p[PntPose.TUMBLE]
	p[PntPose.DEEP] = 10.0
	return p


## Sentences with rests between them: a hand goes up with the first word, marks one or two more, and goes back to where it belongs.
func _talk() -> PackedFloat32Array:
	face = "talking"
	var nth := floori(life / float(SENTENCE))
	var u := fposmod(life, SENTENCE) / float(SENTENCE)
	var one := "talk_b" if nth % 3 == 1 else "talk_a"
	var says := _ease(clampf(u / 0.13, 0.0, 1.0)) * (1.0 - _ease(clampf((u - 0.62) / 0.18, 0.0, 1.0)))
	var other := _ease(clampf((u - 0.30) / 0.14, 0.0, 1.0)) if nth % 3 == 2 else 0.0        # a long one: both hands after one another
	var goal := PntPose.mix(get_pose(one), get_pose("talk_b"), other)
	var p := PntPose.mix(_idle(), goal, says)
	var word := pow(maxf(sin(life * 0.155), 0.0), 3.0) * says                             # the beat of the words
	p[PntPose.HAND_R + 1] -= 0.022 * word
	p[PntPose.HAND_L + 1] -= 0.014 * word
	p[PntPose.NOD] += 4.0 * word
	return p


## One foot of a run or a walk: on the ground it goes back exactly as fast as the ground, so nothing slides. -> [ahead, up, heel]
static func foot(ph: float, stay: float, reach: float, front: float, lift: float, fold: float) -> Vector3:
	ph = fposmod(ph, 1.0)
	if ph < stay:
		var u := ph / stay
		return Vector3(front - reach * u, 0.0, lerpf(-14.0, 0.0, minf(u / 0.18, 1.0)) + 46.0 * smoothstep(0.55, 1.0, u))
	var u := (ph - stay) / (1.0 - stay)
	# behind it folds up, then the knee brings it to the front
	var x := front - reach + reach * _ease(clampf(u * 1.06 - 0.06, 0.0, 1.0)) - 0.07 * sin(PI * minf(u / 0.45, 1.0)) + 0.05 * sin(PI * clampf((u - 0.5) / 0.5, 0.0, 1.0))
	var y := lift * pow(sin(PI * pow(u, 0.72)), 1.25)
	var heel := lerpf(46.0, fold, smoothstep(0.0, 0.35, u)) if u < 0.4 else lerpf(fold, -14.0, smoothstep(0.4, 0.95, u))
	return Vector3(x, y, heel)


func _run(ph: float) -> PackedFloat32Array:
	if has("run_child"):
		return _child(ph)
	var p := _run_plain(ph)
	if _heel >= 0:
		var u := _heel / float(HEEL)
		var on := sin(PI * minf(u * 1.15, 1.0)) if u < 0.87 else 0.0
		p = PntPose.mix(p, get_pose("heel"), on * 0.85)
	return p


## A child runs with short quick steps, bounces, throws its arms about and never runs quite straight.
func _child(ph: float) -> PackedFloat32Array:
	var p := get_pose("run_child")
	var stay := 0.30
	var reach := CHILD_STRIDE * stay
	var r := foot(ph, stay, reach, 0.21, 0.25, 104.0)
	var l := foot(ph + 0.5, stay, reach, 0.21, 0.25, 104.0)
	var sw := cos(TAU * (ph - 0.02))
	var two := cos(TAU * 2.0 * (ph - stay * 0.5))
	var other := sin(TAU * ph)
	p[PntPose.HIPS] = 0.0
	p[PntPose.HIPS + 1] = 0.490 - 0.038 * two
	p[PntPose.YAW] = 30.0 + 14.0 * sw
	p[PntPose.TWIST] = -24.0 * sw
	p[PntPose.LEAN] = 13.0
	p[PntPose.SIDE] = 8.0 * other
	p[PntPose.TIP] = 10.0 * other
	p[PntPose.TILT] = -9.0 * other
	p[PntPose.LOOK] = 16.0
	p[PntPose.HAND_R] += -0.13 * sw
	p[PntPose.HAND_L] += 0.13 * sw
	p[PntPose.HAND_R + 1] += 0.06 * two + 0.05 * other
	p[PntPose.HAND_L + 1] += 0.06 * two - 0.05 * other
	PntPose.put(p, PntPose.FOOT_R, Vector3(r.x, r.y, 0.07))
	p[PntPose.FOOT_R + 3] = r.z
	p[PntPose.FOOT_R + 4] = 26.0
	PntPose.put(p, PntPose.FOOT_L, Vector3(l.x, l.y, -0.055))
	p[PntPose.FOOT_L + 3] = l.z
	p[PntPose.FOOT_L + 4] = -4.0
	face = "glad"
	return p


## Body heights in one round of his run.
func stride() -> float:
	return CHILD_STRIDE if has("run_child") else STRIDE


func _run_plain(ph: float) -> PackedFloat32Array:
	var p := get_pose("run") if has("run") else get_pose("stand")
	var stay := REACH / STRIDE
	var r := foot(ph, stay, REACH, 0.24, 0.27, 96.0)
	var l := foot(ph + 0.5, stay, REACH, 0.24, 0.27, 96.0)
	var sw := cos(TAU * (ph - 0.02))              # 1: the near leg is ahead
	var two := cos(TAU * 2.0 * (ph - stay * 0.5))  # 1: in the middle of a step on the ground
	p[PntPose.HIPS] = 0.0
	p[PntPose.HIPS + 1] = 0.492 - 0.026 * two
	p[PntPose.YAW] = 34.0 + 11.0 * sw
	p[PntPose.TWIST] = -20.0 * sw + 6.0
	p[PntPose.LEAN] = 17.0
	p[PntPose.BEND] = 8.0 + 2.0 * two
	p[PntPose.SIDE] = 4.0 * sin(TAU * ph)
	p[PntPose.LOOK] = 14.0
	p[PntPose.NOD] = -13.0
	PntPose.put(p, PntPose.FOOT_R, Vector3(r.x, r.y, 0.055))
	p[PntPose.FOOT_R + 3] = r.z
	p[PntPose.FOOT_R + 4] = 16.0
	PntPose.put(p, PntPose.FOOT_L, Vector3(l.x, l.y, -0.045))
	p[PntPose.FOOT_L + 3] = l.z
	p[PntPose.FOOT_L + 4] = 6.0
	# the long blade trails behind, the free arm swings with the far... against the near leg
	p[PntPose.BOTH] = 0.0
	PntPose.put(p, PntPose.HAND_R, Vector3(-0.10 - 0.05 * sw, -0.19 + 0.015 * two, 0.20))
	p[PntPose.AIM] = 190.0 + 4.0 * two + 3.0 * sw
	p[PntPose.DEEP] = 10.0
	p[PntPose.GRIP] = -0.17
	PntPose.put(p, PntPose.HAND_L, Vector3(0.05 + 0.19 * sw, -0.17 + 0.09 * absf(sw) * (1.0 if sw > 0.0 else 0.35), -0.13))
	PntPose.put(p, PntPose.ELBOW_L, Vector3(-1.0, -0.45, -0.35))
	PntPose.put(p, PntPose.ELBOW_R, Vector3(-0.7, -0.2, 0.9))
	p[PntPose.FIST_L] = 0.7
	return p


func _walk(ph: float) -> PackedFloat32Array:
	var p := _idle()
	var own := has("walk")
	if own:
		p = get_pose("walk")
	var stay := 0.62
	var reach := WALK_STRIDE * stay
	var r := foot(ph, stay, reach, 0.27, 0.07, 52.0)
	var l := foot(ph + 0.5, stay, reach, 0.27, 0.07, 52.0)
	var sw := cos(TAU * (ph - 0.03))
	var two := cos(TAU * 2.0 * (ph - 0.06))
	p[PntPose.HIPS] = 0.0
	p[PntPose.HIPS + 1] = minf(p[PntPose.HIPS + 1], 0.482) - 0.012 * two
	p[PntPose.YAW] += 8.0 * sw
	p[PntPose.TWIST] += -13.0 * sw
	p[PntPose.LEAN] += 4.0
	p[PntPose.SIDE] += 2.5 * sin(TAU * ph)
	PntPose.put(p, PntPose.FOOT_R, Vector3(r.x, r.y, 0.06))
	p[PntPose.FOOT_R + 3] = r.z
	p[PntPose.FOOT_R + 4] = 28.0
	PntPose.put(p, PntPose.FOOT_L, Vector3(l.x, l.y, -0.045))
	p[PntPose.FOOT_L + 3] = l.z
	p[PntPose.FOOT_L + 4] = 10.0
	if not fig.id.has("weapon"):                  # the arms hang and swing from the shoulder, the elbow gives a little when the hand comes ahead
		var a := get_pose("arms_a")
		var b := get_pose("arms_b")
		var late := cos(TAU * (ph - 0.07))
		var u := 0.5 + 0.5 * late
		for i in PntPose.size:
			if i >= PntPose.HAND_R and i < PntPose.FOOT_R:
				p[i] = lerpf(a[i], b[i], u)
		p[PntPose.HAND_R + 1] -= 0.022 * (1.0 - late * late)
		p[PntPose.HAND_L + 1] -= 0.022 * (1.0 - late * late)
		p[PntPose.TIP] -= 3.0 * sin(TAU * ph)
	elif own:                                     # its weight comes down on the shoulder a moment after the foot, the free arm swings, the chest rolls under it
		var late := cos(TAU * 2.0 * (ph - 0.16))
		p[PntPose.HAND_R + 1] -= 0.012 * late
		p[PntPose.AIM] += 2.6 * late
		p[PntPose.TIP] += 3.0 * sin(TAU * ph + 0.6)
		p[PntPose.NOD] += 2.0 * late
		p[PntPose.HAND_L] += 0.17 * sw
		p[PntPose.HAND_L + 1] += 0.03 * absf(sw)
	else:
		p[PntPose.HAND_R + 1] -= 0.008 * two
	return p

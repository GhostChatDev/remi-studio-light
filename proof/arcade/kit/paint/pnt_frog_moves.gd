class_name PntFrogMoves
extends PntMoves
## How the body "frog" moves: PntMoves with springs for legs. He squats before he jumps, his toes slap, his big head comes late, and his spin is a compass: the point of his
## pencil in the ground, and he flies round it (PntFrogWhirl). His poses are in the  poses.txt  of his own folder; a pose of the kit that he does not have yet is cut down to his size.

const HIS_LOW: float = 0.70                    # his hips against those of a person
const HIS_NEARER: float = 0.86                 # and his arms
const HIS_PUSH: float = 0.42                   # body heights he rises before his toes leave the ground
const HIS_SQUAT: float = 0.19                  # his hips over the ground, deepest
const HIS_DIPS: float = 0.40                   # the part of HIS_PUSH in which he sinks
const HIS_BREATHES: float = 0.105              # his throat, radians a step
const HIS_HEAD: Vector3 = Vector3(0.26, 0.60, 0.034)         # his heavy head on its neck: how strongly it is pulled back, how much of its speed stays, how far it may be off
const HIS_SHAFT: Vector3 = Vector3(0.20, 0.74, 0.046)        # the same for the pencil on his shoulder
const HIS_NODS: float = 230.0                  # degrees his face goes down for each body height his head is behind
const HIS_WARY: int = 170                      # steps after a blow in which he stays in his guard
const HIS_FREE: Array[String] = ["roll", "dash", "backdash", "launched", "ko", "knockdown", "climb", "beetle", "up"]        # here the pencil goes with his body, not by PntFrogWay
const HIS_FLIPS: float = 0.38                  # the part of the end of any other blow after which he takes the pencil home
const HIS_WINDS: int = 11                       # steps of the wind-up of his compass
const HIS_CARRIES_ON: int = 110
const HIS_PLANTS: Vector2 = Vector2(3.0, 5.0)    # striking out of the run: steps until the foot ahead stands, and until all of him does
const HIS_FACE: int = 5                    # steps each face stays at least
const HIS_SETTLES: int = 16                    # steps from one way to hold the pencil to another
const ROLLS_ON: Array = [[0.0, "roll_in", 0.0], [0.13, "roll_in", 16.0], [0.44, "tuck", 178.0], [0.70, "tuck", 292.0], [0.86, "roll_out", 352.0], [1.0, "roll_out", 360.0]]      # his roll: part of it, pose, degrees
const HIS_BAR_AT: Vector2 = Vector2(0.14, 0.74)       # parts of it: the pencil is before his shins, and it goes back to his shoulder
const HIS_DRAUGHT: Vector3 = Vector3(-0.0035, 0.0, -0.001)            # as he leaps his scarf is blown out behind his back
const HIS_SQUASH: Vector2 = Vector2(0.34, 0.66)

static var _cut: Dictionary = {}           # folders whose poses are cut down

var solve: PntFrogSolve = null             # PntFrogSkin gives it
var ring: float = -1.0                     # degrees he has flown round his pencil, -1: he does not
var _stood: float = 0.30                   # his hips over the ground when he leapt
var risen: float = 0.0                      # body heights over where he left the ground, PntFrogSkin counts it
var run := PntFrogRun.new()
var way_ := PntFrogWay.new()               # the pencil from one hold to another
var wary: int = 0                          # steps he still stands in his guard: PntFrogSkin sees foes, a blow says it too
var carried: int = 0                       # steps he keeps it on his shoulder before he sets it down again
var went: float = NAN                      # body heights he went ahead since the last step, and how high he is: PntFrogSkin counts them
var high: float = NAN
var _hold: String = ""                     # how he holds the pencil while he stands
var _off_head: Vector4 = Vector4.ZERO      # how far his head is off (ahead, up) and how quickly it goes
var _off_shaft: Vector2 = Vector2.ZERO
var _body_was: Array[Vector2] = []
var _t_was: float = 0.0
var _no_melt: bool = false
var _long: float = 1.0
var _tip: Vector2 = Vector2.ZERO
var _flat: Vector2 = Vector2(1.0, 0.0)
var _last: PackedFloat32Array = []
var _own: Dictionary = {}
var homing: bool = false                   # the blow is over, he takes the pencil back
var whirl := PntFrogWhirl.new()
var _about: bool = false                   # he hops round on the spot
var _was_free: bool = false
var _shown: String = ""                    # his face, and for how many steps he has had it
var _shown_for: int = 0
var air := PntFrogAir.new()
var said: Dictionary = {}                  # what the hero says of himself in this step
var _set_out: Vector3 = Vector3.ZERO       # where the pencil pointed when the blow began


func _init(of: PntFigure) -> void:
	super(of)
	beats = Carried.new()
	var file := of.folder.path_join("poses.txt")
	if FileAccess.file_exists(file):
		for line in FileAccess.get_file_as_string(file).split("\n"):
			if line.begins_with("pose "):
				_own[line.get_slice(" ", 1).strip_edges()] = true
	if not _cut.has(of.folder) or _cut[of.folder] != book:
		_cut[of.folder] = book
		for name: String in book:
			if not _own.has(name):
				var p: PackedFloat32Array = book[name].p
				p[PntPose.HIPS + 1] *= HIS_LOW
				for i: int in [PntPose.HAND_R, PntPose.HAND_L]:
					PntPose.put(p, i, PntPose.vec(p, i) * HIS_NEARER)
				for i: int in [PntPose.FOOT_R + 1, PntPose.FOOT_L + 1]:
					p[i] *= HIS_LOW


## The names of his blows in his list (data/hero.json of the game) and the lines of poses they are drawn with. A list with the names of the kit works too.
const HIS_NAMES: Dictionary = {"tip": "reed_1", "swing": "reed_2", "eraser_end": "reed_3", "great_swing": "ferry", "upstroke": "rise", "underline": "undertow", "cross_out": "cross",
	"round_stroke": "round", "air_stroke_1": "wing_1", "air_stroke_2": "wing_2", "over_stroke": "wing_3", "full_stop": "stone", "lift_stroke": "rise"}


func blow_of(state: Dictionary) -> String:
	if state.clip in HIS_NO_BLOWS:
		return ""
	if state.clip in PntFrogAir.MINE:
		return state.clip
	var a: String = HIS_NAMES.get(state.get("attack", ""), "")
	if a == "":
		return super(state)
	if a in PntFrogAir.MINE or PntFrogBlow.has(a):
		return a if state.get("phase", "") in ["startup", "active", "recovery"] else ""
	var one := state.duplicate()
	one.attack = a
	return super(one)


## The second jump: a frog's kick into the air itself.
func jump_again() -> void:
	air.leaps()


## True: this pose is his own, not one of a person cut down to his size.
func owns(name: String) -> bool:
	return _own.has(name)


## His blows leave the line of his pencil, no torn picture of himself.
func leaves_ghost() -> bool:
	return false


func stride() -> float:
	return float(PntFrogRun.gait.long)


## His pencil goes where his poses say; PntFrogHold keeps it out of him. So nothing turns it on its own way outside a blow.
class Carried extends PntBeats:
	func carry(_p: PackedFloat32Array, _most: float, _turned: bool, _running: bool) -> void:
		pass


## While he runs, turns, brakes or comes down from his compass his feet are his own.
func stands() -> bool:
	return (super() or PntFrogBlow.has(blow)) and run.brake < 0 and not _about and whirl.left < 0


## The melting of one move into the next, but not where a move begins out of the last one by itself.
func _melt(goal: PackedFloat32Array, soft: int) -> void:
	if act != "" and act_t > 1:                   # what he does goes on, however he would stand now
		return
	if _no_melt:
		_off_left = 0
		return
	super(goal, soft)
	if goal[PntPose.TUMBLE] == 0.0:
		_off[PntPose.TUMBLE] = wrapf(_off[PntPose.TUMBLE], -180.0, 180.0)
		# what the pencil does from one hold to the next is the thing of PntFrogWay
		for i: int in [PntPose.AIM, PntPose.DEEP, PntPose.SLIDE, PntPose.PRESS, PntPose.BOTH, PntPose.HAND_R, PntPose.HAND_R + 1, PntPose.HAND_R + 2]:
			_off[i] = 0.0


func _before(c: String, name: String, way_: float, turned: bool, running: bool) -> void:
	var was := clip
	var ran := _ran
	if talks:                                                    # who talks is not bored
		_quiet = 0
	super(c, name, way_, turned, running)
	if beats.plays() and beats.t == 0 and was == "run":          # his brake is a move of its own
		beats.drop()
	_no_melt = false
	if name != "":
		wary = HIS_WARY
		if name != blow or was != "blow":
			_sprints = was == "run"
	if c != "idle" or name != "" or turned:
		_about = false
		if name != "spin" or turned:
			whirl.left = -1
	if c == "run" and run.brake >= 0 and not turned and was == "run":
		_no_melt = true
		if went > run._speed + 0.004 and running:    # he runs on after all
			run.begin(now)
		run._speed = went if running and not is_nan(went) else run._speed
	elif c == "run" and (was != "run" or turned):
		_no_melt = true
		if was in AIR:
			_no_melt = false
			run.lands()
		elif turned:
			run.turns(now)
		else:
			run.begin(now)
	elif was == "run" and c in ["idle", "crouch"] and name == "":
		if run.turn >= 0 and run.turn < PntFrogRun.HOPS and c == "idle":        # a short tap: he hops round all the same
			_about = true
			_no_melt = true
		elif ran > 9 and run.brake < 0:
			_no_melt = true
			run.brakes(now)
	elif c != "idle" or name != "":
		run.brake = -1
	if run.brake >= 0 or _about or name == "spin" or whirl.left >= 0:
		_no_melt = true


func step(state: Dictionary, how: Dictionary = {}, running: bool = true) -> PackedFloat32Array:
	ring = -1.0
	_long = 1.0
	homing = false
	said = state
	if air.pond >= 0 and running:
		air.pond = air.pond + 1 if air.pond < 20 and state.clip in ["jump", "apex", "fall"] else -1
	if solve != null:
		solve.gust = HIS_DRAUGHT if clip in ["jump", "apex"] else Vector3.ZERO
		if _was_free and running:                     # where it really pointed is where the next move begins
			way_.arm = solve.weapon_way
			if solve.plant != Vector3.INF:
				way_.hand = Vector3(0, solve.holds_at.x, 0) - solve.middle_at
				way_.slide = fig.weapon_ends().y - solve.holds_at.x
			elif solve.bar > 0.0 or solve.slung > 0.0:
				way_.hand = solve.held - solve.middle_at
				way_.slide = solve._slides
				PntPose.put(now, PntPose.HAND_R, way_.hand)
				now[PntPose.SLIDE] = way_.slide
		if running and now[PntPose.REST] > 0.0 and solve.lifted != 0.0:       # rolling he lies on the floor wherever that is: what comes next begins from there
			for i: int in [PntPose.HIPS, PntPose.FOOT_R, PntPose.FOOT_L]:
				now[i + 1] += solve.lifted
			now[PntPose.REST] = 0.0
		if running:                                  # once round is not round again
			now[PntPose.TUMBLE] = wrapf(now[PntPose.TUMBLE], -180.0, 180.0)
		if way_.arm != Vector3.ZERO:
			var a := PntPose.aim_of(way_.arm)
			now[PntPose.AIM] = a.x + roundf((now[PntPose.AIM] - a.x) / 360.0) * 360.0
			now[PntPose.DEEP] = a.y
		solve.above = risen
		solve.strikes = 0.0
		solve.plant = Vector3.INF
		solve.spins = Vector3.ZERO
		if state.clip != "whirligig":
			solve.hub = Vector3.INF
		solve.bar = 0.0
		solve.slung = 0.0
		solve.slung_stands = 0.0
		solve.slung_at = 0.05
		solve.pins.clear()
		solve.loose = Vector3.INF
	_runs = running
	if running:
		wary = maxi(wary - 1, 0)
		carried = maxi(carried - 1, 0) if clip == "idle" else HIS_CARRIES_ON
	var was := _facing
	var facing: float = how.get("facing", state.get("facing", 1))
	if was != 0.0 and facing != was:
		way_.turned()
		if solve != null:
			solve.mirror()
	if state.get("clip", "") != "jump" and not _last.is_empty():
		_stood = clampf(_last[PntPose.HIPS + 1], HIS_SQUAT, 0.42)
	var was_clip := clip
	var was_blow := blow
	var p := super(state, how, running)
	_new = _new or was_clip != clip or was_blow != blow           # it may begin while the world stands still
	_rolls_on(p, _new, running)
	if running:
		_new = false
	_whirls_on(p, running)
	_swings_past(p, was_clip, was_blow, running)
	_heavy(p, was != facing, running)
	if clip == "idle" and _in == 0 and stands() and was_clip == "run" and not _last.is_empty():        # a short tap: his feet stay where they are, and then he sets them right
		for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
			p[i] = _last[i] - (0.0 if is_nan(went) else went)
			p[i + 2] = _last[i + 2]
	went = NAN
	if clip in ["climb", "wall_slide"] and _in == 0:
		_off_left = mini(_off_left, 4)
		_off_long = 4
	if clip == "jump" and _in == 0:                 # into the squat at once, or he would be up before he was down
		_off_left = mini(_off_left, 2)
		_off_long = 2
	_was_free = ring >= 0.0 or solve != null and solve.plant != Vector3.INF or twirl >= 0 or (p[PntPose.REST] > 0.0 or p[PntPose.DROP] > 0.0) and not clip in ["idle", "run"] or act != "" and p[PntPose.DROP] > 0.0 or solve != null and solve.slung > 0.0 or clip in HIS_FREE or blow != "" and not homing
	if solve != null:
		way_._turns = clip == "run"
		way_.lead(p, solve, _was_free, running)
		solve.room = way_.near_home
		solve.quiet = (blow == "" or homing) and not _was_free
		solve.straight = smear <= 0.0
		solve.throws = blow != "" and _phase in ["startup", "active"] and not homing or ring >= 0.0 or solve.spins != Vector3.ZERO or solve.plant != Vector3.INF
		solve.spares = not (blow != "" and _phase == "active" and not homing) and ring < 0.0
		solve.hastes = clip != "run" and (homing or not blow in ["spin", "round", "pencil_wheel"]) and not clip in HIS_FREE
		solve.solid = solve.spares or blow in ["spin", "undertow"]
		var with := way_.share() * 0.8
		if with > 0.0:                               # wherever he is, he bows his head under it
			var to_ := PntFrogWay.looks(way_.place)
			p[PntPose.LOOK] = lerpf(p[PntPose.LOOK], to_.x, with)
			p[PntPose.NOD] = lerpf(p[PntPose.NOD], to_.y, with)
		if running:
			_with = move_toward(_with, with if homing or clip in ["idle", "land"] and run.brake < 0 and not _about else 0.0, 0.14)
		if _with > 0.0 and (homing or clip in ["idle", "land"] and run.brake < 0 and not _about):         # his body turns with it
			var to := PntFrogWay.stands(way_.place)
			p[PntPose.YAW] = lerpf(p[PntPose.YAW], to.x, _with)
			p[PntPose.TWIST] = lerpf(p[PntPose.TWIST], to.y, _with)
			p[PntPose.LEAN] = lerpf(p[PntPose.LEAN], to.z, _with)
	if running:
		awake = HIS_AWAKE if blow != "" else maxi(awake - 1, 0)
	if awake > 0 and face == "calm" and (homing or blow == "" and clip == "idle" and run.brake < 0):       # what a blow that was: his eyes stay wide and his grin on for a moment
		face = "keen"
	if clip in ["hurt", "hit_mid", "launched", "beetle", "up"] and blow == "":
		_ached = HIS_ACHES
	elif _ached > 0:
		if running:
			_ached -= 1
		if blow != "" or not clip in ["idle", "land"]:
			_ached = 0
		else:                                     # it still hurts; then he shakes it off, and there is his smile again
			var t := HIS_ACHES - _ached
			face = "ouch" if t < HIS_SMARTS else ("worried" if _ached > 5 else "glad")
			var shakes := smoothstep(HIS_SMARTS - 3.0, HIS_SMARTS + 3.0, t) * smoothstep(0.0, 9.0, _ached)
			p[PntPose.LOOK] += 26.0 * sin(t * 0.72) * shakes
			p[PntPose.TILT] += 7.0 * sin(t * 0.72 - 0.8) * shakes
	if giddy > 0:
		if running:
			giddy -= 1
		if blow != "" and blow != "spin" or not clip in ["idle", "blow", "spin"]:
			giddy = 0
		else:                                     # the world still goes round: his head once more, and his eyes
			var a := TAU * giddy / 26.0
			var much := smoothstep(0.0, 16.0, giddy) * smoothstep(0.0, 6.0, HIS_GIDDY - giddy)
			face = "whoops" if giddy > 16 else "glad"
			p[PntPose.LOOK] += 20.0 * sin(a) * much
			p[PntPose.TILT] += 13.0 * cos(a) * much
			p[PntPose.LEAN] += 4.0 * sin(a - 0.9) * much
			p[PntPose.SIDE] += 4.0 * cos(a - 0.9) * much
	_holds_face(running)
	now = p.duplicate()
	if was != 0.0 and was != _facing and not _last.is_empty():
		_last = PntPose.mirrored(_last)
	_late(p, running)
	return p


const HIS_GIDDY: int = 52                  # steps
var giddy: int = 0                         # after his compass, 0: no more
const HIS_ACHES: int = 38                  # steps after a blow in which he feels it, and the first of them with his face drawn together
const HIS_SMARTS: int = 12
var _ached: int = 0
const HIS_ROLLS: float = 7.0               # degrees a step: turning over so quickly he does not stop because something else begins
const HIS_FADES: Vector2 = Vector2(6.0, 16.0)      # steps in which he comes round to his feet
const HIS_JERK: float = 19.0               # so many degrees a step more than in the step before his trunk can turn, not more
const TRUNK: Array[String] = ["yaw", "lean", "bow", "side", "twist", "bend", "crunch", "tip"]
var _rolled: Vector2 = Vector2.ZERO        # how far he was turned over, and how quickly that went
var _fade: Vector3 = Vector3(-1, 0, 0)     # step, how many, degrees still to go
var _with: float = 0.0                     # so much his body has turned to where the pencil is on its way home
var _turned_by: float = 0.0


## Out of a roll or a wheel into something else, a blow of a foe too: he turns on the same way round, slower and slower, onto his feet, and never back against his swing.
func _rolls_on(p: PackedFloat32Array, fresh: bool, running: bool) -> void:
	if fresh and running and absf(_rolled.y) > HIS_ROLLS and not (clip in ["roll", "launched", "beetle", "ko"] or blow in ["pencil_wheel", "round"]):
		var rest := fposmod(-_rolled.x * signf(_rolled.y), 360.0)
		if rest > 325.0:
			rest -= 360.0
		_fade = Vector3(0.0, clampf(1.7 * absf(rest) / absf(_rolled.y), HIS_FADES.x, HIS_FADES.y), rest * signf(_rolled.y))
	if fresh and _fade.x >= 0.0 and (clip == "roll" or blow in ["pencil_wheel", "round"]):
		_fade.x = -1.0
	if _fade.x >= 0.0:
		_fade.x += 1.0 if running else 0.0
		var u := minf(_fade.x / _fade.y, 1.0)
		var left := -_fade.z * (1.0 - u) * (1.0 - u)
		if blow != "":                         # his blow goes where it goes, however he still turns
			p[PntPose.AIM] += left - p[PntPose.TUMBLE]
		p[PntPose.TUMBLE] = left
		p[PntPose.REST] = maxf(p[PntPose.REST], (1.0 - u) * float(not _air))
		_off[PntPose.TUMBLE] = 0.0
		if u >= 1.0:
			_fade.x = -1.0
	if running:
		var by := wrapf(p[PntPose.TUMBLE] - _rolled.x, -180.0, 180.0)
		_rolled = Vector2(p[PntPose.TUMBLE], by)


## The same for his way round the pencil: whatever he does instead, he still comes round to where he looks.
func _whirls_on(p: PackedFloat32Array, running: bool) -> void:
	if _ringed and ring < 0.0 and whirl.left < 0 and not _last.is_empty():
		var rest := fposmod(_last[PntPose.ROUND], 360.0)
		if rest > 320.0:
			rest -= 360.0
		_about_left = Vector3(0.0, clampf(1.8 * absf(rest) / PntFrogWhirl.FLIES, 5.0, 14.0), rest)
	if ring >= 0.0:
		_about_left.x = -1.0
	if _about_left.x >= 0.0:
		_about_left.x += 1.0 if running else 0.0
		var u := minf(_about_left.x / _about_left.y, 1.0)
		p[PntPose.ROUND] = _about_left.z * (1.0 - u) * (1.0 - u)
		_off[PntPose.ROUND] = 0.0
		if u >= 1.0:
			_about_left.x = -1.0
	if running:
		_ringed = ring >= 0.0


## A blow out of the run: his front foot stands, the freeze holds all of him, and then what is not foot runs on for a few steps: hips over the foot, chest after them, the scarf past him.
func _swings_past(p: PackedFloat32Array, was_clip: String, was_blow: String, running: bool) -> void:
	if blow != "" and was_blow == "":
		_was_fast = was_clip == "run" and not _air
		_past_for = 0
	elif blow == "" or _air or ring >= 0.0:
		_was_fast = false
	if not _was_fast or not homing:
		return
	if running:
		_past_for += 1
	var u := clampf(_past_for / SWINGS_PAST.y, 0.0, 1.0)
	var on := sin(PI * minf(u * 1.35, 1.0)) if u < 0.37 else 0.5 + 0.5 * cos(PI * (u - 0.37) / 0.63)        # quickly there, slowly back
	p[PntPose.HIPS] += SWINGS_PAST.x * on
	p[PntPose.HIPS + 1] -= 0.025 * on
	p[PntPose.LEAN] += 9.0 * on
	p[PntPose.NOD] += 7.0 * on
	if solve != null and _past_for < 5:
		solve.gust = Vector3(0.05, 0.012, 0.03)


const SWINGS_PAST: Vector2 = Vector2(0.20, 16.0)      # body heights his hips run on, and steps until they are back over his feet
var _was_fast: bool = false
var _past_for: int = 0
var _new: bool = false
var _about_left: Vector3 = Vector3(-1, 0, 0)       # step, how many, degrees still to go
var _ringed: bool = false


## His trunk has weight: it does not turn from one thing to the next in a single picture.
func _heavy(p: PackedFloat32Array, turned: bool, running: bool) -> void:
	if _last.is_empty() or turned or ring >= 0.0:
		_turned_by = 0.0
		return
	var was := _last
	var by := rad_to_deg(PntFrogSolve.chest_of(was).get_rotation_quaternion().angle_to(PntFrogSolve.chest_of(p).get_rotation_quaternion()))
	var most := _turned_by + HIS_JERK * (0.8 if clip == "hurt" and _in > 1 else 0.37 if clip == "run" and blow == "" or _about_left.x >= 0.0 else 1.0)
	if by > most:
		for word in TRUNK:
			var i: int = PntPose.at[word]
			p[i] = lerpf(was[i] + (roundf((p[i] - was[i]) / 360.0) * 360.0 if word == "yaw" else 0.0), p[i], most / by)
		by = most
	if running:
		_turned_by = by


## A face that comes for a moment only is a twitch: it stays for a few steps before the next one may come, unless he is hurt.
func _holds_face(running: bool) -> void:
	if face != _shown and _shown_for < HIS_FACE and _shown != "" and not clip in ["hurt", "hit_mid", "launched", "ko"]:
		face = _shown
	elif face != _shown:
		_shown = face
		_shown_for = 0
	if running:
		_shown_for += 1


## His head is heavy and the pencil heavier: they come after the body, go over their goal and swing back. And all of him is a spring: long on the way up, flat when he lands.
func _late(p: PackedFloat32Array, running: bool) -> void:
	if _last.is_empty():
		_last = p.duplicate()
	if running:
		var chest := deg_to_rad(p[PntPose.LEAN] + 0.5 * p[PntPose.BEND])
		var here := Vector2(p[PntPose.HIPS] + 0.28 * sin(chest), p[PntPose.HIPS + 1] + 0.28 * cos(chest) + (0.0 if is_nan(high) else high))
		if _body_was.size() == 2 and here.distance_to(_body_was[1]) < 0.25:
			var pushed := here - 2.0 * _body_was[1] + _body_was[0]          # what the body does with a jerk, head and pencil don't do at once
			pushed = pushed.limit_length(0.05)
			var v := (Vector2(_off_head.z, _off_head.w) - Vector2(_off_head.x, _off_head.y) * HIS_HEAD.x) * HIS_HEAD.y - pushed * 0.8
			var o := (Vector2(_off_head.x, _off_head.y) + v).limit_length(HIS_HEAD.z)
			_off_head = Vector4(o.x, o.y, v.x, v.y)
			_off_shaft.y = (_off_shaft.y - _off_shaft.x * HIS_SHAFT.x) * HIS_SHAFT.y - pushed.y * 1.5
			_off_shaft.x = clampf(_off_shaft.x + _off_shaft.y, -0.004, HIS_SHAFT.z)
		else:
			_body_was.assign([here, here])
			_off_shaft = Vector2.ZERO
			_off_head = Vector4.ZERO
		_body_was = [_body_was[1], here]
		_tip.y = (_tip.y - _tip.x * 0.24) * 0.72 + clampf(p[PntPose.TWIST] + p[PntPose.YAW] - _last[PntPose.TWIST] - _last[PntPose.YAW], -14.0, 14.0) * 0.06
		_tip.x = clampf(_tip.x + _tip.y, -7.0, 7.0)
		var goal := clampf(1.0 - _off_head.y * 2.2, 0.90, 1.10)
		match clip:
			"jump": goal = 1.10 - 0.05 * minf(_in / 14.0, 1.0)
			"fall": goal = 1.0 + 0.09 * minf(_in / 14.0, 1.0)
			"land": goal = 0.93
		if beats.plays() and beats.t < 7:
			goal = 1.0 - 0.17 * beats.power
			_long = 1.0 - 0.10 * beats.power
		elif clip == "jump":
			_long = 1.10
		_flat.y = (_flat.y + (goal - _flat.x) * HIS_SQUASH.x) * HIS_SQUASH.y
		_flat.x = clampf(_flat.x + _flat.y, 0.78, 1.20)
		_last = p.duplicate()
	var much := 0.4 if calm else 1.0
	p[PntPose.NOD] += clampf(-_off_head.y * HIS_NODS, -9.0, 9.0) * much
	p[PntPose.TILT] += _tip.x * much
	if solve != null:
		if running:
			solve.lives = true
		solve.squash = lerpf(1.0, _flat.x, much)
		solve.stretch = lerpf(solve.stretch, lerpf(1.0, _long, much), 0.5) if clip != "run" else lerpf(1.0, _long, much)
		solve.head_off = Vector3(_off_head.x, _off_head.y, 0) * much if ring < 0.0 else Vector3.ZERO      # so near to the pencil his head may not swing
		solve.hop = _off_shaft.x * much
		var breath := 0.5 - 0.5 * cos(life * HIS_BREATHES)
		var quick := 0.10 * (0.5 - 0.5 * cos(life * 0.62)) * smoothstep(0.2, 0.7, sin(life * 0.021))        # now and then it flutters, as a frog's does
		solve.throat = (0.95 * breath * breath * breath + quick) if clip == "idle" and run.brake < 0 else (0.35 * breath + quick if clip == "talk" else 0.12)
	if clip in ["jump", "apex", "fall"]:
		p[PntPose.OPEN] = maxf(p[PntPose.OPEN], 0.35)


## Three ways to stand: in peace he leans on his pencil like on a staff; near a foe it lies on his shoulder, both hands on it, knees bent; after a run it is still where he carried it.
func hold() -> String:
	return "guard" if wary > 0 else ("carry" if carried > 0 else "stand")


func _idle() -> PackedFloat32Array:
	var on := hold()
	if on != _hold:
		if _hold != "" and clip == "idle" and _in > 0 and run.brake < 0 and act == "":
			_melt(_standing(on), HIS_SETTLES if on == "guard" else HIS_SETTLES + 6)
		_hold = on
	return _standing(on)


func _standing(on: String) -> PackedFloat32Array:
	var still := 0.4 if calm else 1.0
	var pace := 74.0 if on == "guard" else float(BREATH)
	var k := 0.5 - 0.5 * cos(TAU * life / pace)
	var p := PntPose.mix(get_pose(on), get_pose(on + "_b") if has(on + "_b") else get_pose(on), k * (1.0 if on == "guard" else still))
	p[PntPose.CRUNCH] -= 4.0 * k * still          # the chest fills
	p[PntPose.HIPS + 1] += 0.004 * k * still
	p[PntPose.HAND_R + 1] += 0.008 * k
	p[PntPose.NOD] -= 1.6 * sin(TAU * life / pace - 0.7)
	# now and then his weight goes to the other leg, and once in a while he looks aside
	var lean := (smoothstep(-0.25, 0.25, sin(TAU * life / 420.0)) * 2.0 - 1.0) * still * (0.4 if on == "guard" else 1.0)
	p[PntPose.HIPS] += 0.013 * lean
	p[PntPose.SIDE] += 2.6 * lean
	p[PntPose.TIP] -= 2.2 * lean
	p[PntPose.TILT] += 3.0 * lean
	var aside := fposmod(life + 130.0, 640.0)
	var far := smoothstep(0.0, 14.0, aside) * (1.0 - smoothstep(64.0, 86.0, aside)) if aside < 90.0 and on != "guard" else 0.0
	p[PntPose.LOOK] += (5.0 * sin(life * 0.011) + 26.0 * far) * still
	if weary > 0.0:
		face = "hurt" if weary > 0.5 and sin(life * 0.02) > 0.2 else "worried"
		var tired := get_pose("weary")
		var hard := 0.5 - 0.5 * cos(TAU * life / 52.0)
		tired[PntPose.CRUNCH] -= 7.0 * hard
		tired[PntPose.HIPS + 1] += 0.010 * hard
		tired[PntPose.NOD] -= 6.0 * hard
		return PntPose.mix(p, tired, weary)
	return p


func _go(c: String, t: float, how: Dictionary) -> PackedFloat32Array:
	if air.pond >= 0 and c in ["jump", "apex", "fall"]:
		return _shouldered(air.pond_leap(self, get_pose("apex")))
	match c:
		"idle":
			if talks and act == "" and wary == 0 and not _about and run.brake < 0:
				return acts_.talks(self)
			if _about:
				face = "keen"
				var p := run.about(get_pose("run"), _gone(t), _runs)
				if run.turn >= PntFrogRun.HOPS:
					_about = false
					run.turn = -1
					_melts_next = 9
				_hold = "carry"
				carried = HIS_CARRIES_ON
				return p
			if whirl.left >= 0:
				var p := whirl.lands(self, _standing("guard"), _runs)
				if whirl.left < 0:
					_melts_next = 14
				return p
			if _melts_next > 0:
				_hold = hold()
				var p := _standing(_hold)
				_no_melt = false
				_melt(p, _melts_next)
				_melts_next = 0
				return p
			if run.brake >= 0:
				return _stops(t)
			return _idle()
		"run":
			face = "keen"
			if run.brake >= 0:
				return _stops(t)
			var by := _gone(t)
			if run.slows(by) and _runs and _ran > 9:
				run.brakes(now, run_speed)
				went = by
				return _stops(t)
			run_speed = by
			var p := run.step(get_pose("run"), by, _runs)
			_long = PntFrogRun.line(PntFrogRun._row("stretch"), run.at) if run.turn < 0 or run.turn >= PntFrogRun.HOPS else 1.0
			return p
		"jump":
			face = "effort" if _in < 4 else "keen"
			return _shouldered(_leap(t))
		"apex":
			face = "keen"
			return _shouldered(PntPose.mix(get_pose("apex"), get_pose("fall"), maxf(t - 0.5, 0.0) * 0.6))
		"fall":
			face = "surprised" if _in > 26 else "keen"
			var p := PntPose.mix(get_pose("apex"), get_pose("fall"), _ease(minf(_in / 11.0, 1.0)))
			var flap := minf(_in / 20.0, 1.0) * (0.3 if calm else 1.0)
			p[PntPose.HAND_L + 1] += 0.030 * sin(life * 0.55) * flap
			p[PntPose.FOOT_R] += 0.018 * sin(life * 0.5) * flap
			p[PntPose.FOOT_L] -= 0.018 * sin(life * 0.5) * flap
			return _shouldered(p)
		"land":
			if beats.plays():
				return _idle()
			var p := PntPose.mix(_shouldered(get_pose("land")), _idle(), _ease(clampf((t - 0.15) / 0.85, 0.0, 1.0)))
			if way_.goes() and solve != null:     # the pencil is still on its way home: his far hand lets go of it slowly
				PntPose.put(p, PntPose.HAND_L, PntPose.vec(p, PntPose.HAND_L).lerp(solve._palm("l") - solve.middle_at, 0.5))
			return p
		"crouch": return _shouldered(get_pose("land"))
		"talk": return acts_.talks(self)
		"wall_slide", "climb", "walk", "wade", "tongue", "swing", "launched", "beetle", "up", "snatched", "ko", "hurt", "hit_mid", "hit_high", "hit_low", "knockdown": return acts_.does(self, c, t, how)
	return super(c, t, how)


var talks: bool = false                    # he speaks: PntSkin.talk()
var acts_ := PntFrogActs.new()             # walls, water, tongue, being hit, talk
const HIS_WORDS_OF_ACTS: Dictionary = {"doodle": "oar", "fly": "mote", "yawn": "stretch", "cheer": "win", "small": "afraid"}


func play(name: String) -> bool:
	return super(HIS_WORDS_OF_ACTS.get(name, name))


func _act(p: PackedFloat32Array, walks: bool, running: bool) -> PackedFloat32Array:
	return acts_.lives(self, super(p, walks, running))


const HIS_NO_BLOWS: Array[String] = ["tongue", "swing", "launched", "beetle", "up", "snatched", "walk", "wade", "wall_slide", "climb"]       # they go on in phases too, but no pencil strikes
const HIS_AWAKE: int = 20                  # steps after a blow in which he grins and does not blink
var awake: int = 0
var run_speed: float = 0.0                 # body heights a step, before he let go
var _melts_next: int = 0                   # so many steps for what comes after a move that kept his feet itself


## Over the shoulder and up again. The pencil comes before his shins first, in his first steps, and turns with him like a bar; only when he is on his feet it goes back.
func _roll(t: float) -> PackedFloat32Array:
	var i := 0
	while i < ROLLS_ON.size() - 2 and t > float(ROLLS_ON[i + 1][0]):
		i += 1
	var u := clampf((t - float(ROLLS_ON[i][0])) / (float(ROLLS_ON[i + 1][0]) - float(ROLLS_ON[i][0])), 0.0, 1.0)
	var p := PntPose.mix(get_pose(ROLLS_ON[i][1]), get_pose(ROLLS_ON[i + 1][1]), _ease(u))
	p[PntPose.TUMBLE] = lerpf(ROLLS_ON[i][2], ROLLS_ON[i + 1][2], u)
	p[PntPose.REST] = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.90, 1.0, t))
	if solve != null:
		solve.shown = smoothstep(0.45, 0.62, t)
		solve.bar = smoothstep(0.0, HIS_BAR_AT.x, t) * (1.0 - smoothstep(HIS_BAR_AT.y, 1.0, t))
	return p


## The brake. When it is over he smiles as ever.
func _stops(t: float) -> PackedFloat32Array:
	if run.brake == 0 and clip == "idle":
		run._on = maxf(run._on, run_speed)
	var p := run.stop(_standing("carry"), get_pose("brake"), get_pose("pulled"), _gone(t), _runs)
	_hold = "carry"
	carried = HIS_CARRIES_ON
	face = "whoops" if run.brake >= 0 and run.brake < 18 else ("glad" if run.brake >= 0 and run.brake < 32 else "calm")
	return p


## Off the ground: he is down in the squat, his feet stay where they stand while his body already rises, his legs unfold until they are one long line, then his toes let go
## and he draws them up.
func _leap(t: float) -> PackedFloat32Array:
	var up := PntPose.mix(get_pose("spring"), PntPose.mix(get_pose("jump"), get_pose("apex"), t * t * 0.8), _ease(clampf((_in - 7.0) / 9.0, 0.0, 1.0)))
	var push := clampf(risen / HIS_PUSH, 0.0, 1.0)
	if push >= 1.0:
		return up
	var squat := get_pose("land")
	var p := PntPose.mix(squat, get_pose("spring"), push * push * (3.0 - 2.0 * push) if _in > 1 else 0.0)
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:              # in the world they stand still, so in his own picture they go down
		PntPose.put(p, i, PntPose.vec(squat, i).lerp(PntPose.vec(p, i), push * 0.6) * Vector3(1, 0, 1) + Vector3(0, -risen, 0))
		p[i + 3] = lerpf(0.0, 78.0, push)
	# seen from the ground his hips go down first, and only then shoot up: that is the squat, though the leap itself never waits
	var over := lerpf(_stood, HIS_SQUAT, _ease(push / HIS_DIPS)) if push < HIS_DIPS else lerpf(HIS_SQUAT, 0.50 + HIS_PUSH, pow((push - HIS_DIPS) / (1.0 - HIS_DIPS), 1.4))
	p[PntPose.HIPS + 1] = over - risen
	return p


## In the air and in a squat it lies on his shoulder.
func _shouldered(p: PackedFloat32Array) -> PackedFloat32Array:
	behind = true
	return p


## Body heights since the last step: the skin has measured it; without a skin the round of the run tells it.
func _gone(t: float) -> float:
	var by := fposmod(t - _t_was, 1.0) * stride()
	if by > 0.5 * stride():
		by = 0.0
	_t_was = t
	return went if not is_nan(went) else by


func _blow(name: String, phase: String, t: float, steps: int, spin: int) -> PackedFloat32Array:
	if name in PntFrogAir.MINE:
		return _spins(name, phase, t, steps)
	if PntFrogBlow.has(name):
		return _strikes(name, phase, t, steps)
	if name != "spin":
		var p := super(name, phase, t, steps, spin)
		if phase == "recovery" and t > HIS_FLIPS:
			_takes_home(p)
		return p
	if phase == "over":
		if whirl.left < 0:
			whirl.comes_down()
		return whirl.lands(self, _standing("guard"), _runs)
	return whirl.step(self, spin, maxi(_spin_wind, HIS_WINDS))


## The blows of his whole body in the air (PntFrogAir). The round stroke comes from his list, the others from his hero.
func _spins(name: String, phase: String, t: float, steps: int) -> PackedFloat32Array:
	if _in == 0:
		air.begin(self)
	var how_ := said
	if name == "round":
		var k := 0.0
		match phase:
			"startup":
				_start = steps
				k = t * steps - 0.5
			"active":
				_active = steps
				k = _start + t * maxf(steps - 1.0, 1.0)
			_:
				k = _start + _active - 1.0 + t * steps
				if t > 0.42:
					_takes_home_in_air = true
		how_ = {"step": k, "long": _start + _active + (steps if phase == "recovery" else 9) * 0.12}
	var p := air.step(self, name, how_, _runs)
	if _takes_home_in_air:
		_takes_home_in_air = false
		p = PntPose.mix(p, get_pose("fall"), _ease(clampf((t - 0.42) / 0.50, 0.0, 1.0)))
		smear = 0.0
		var grip := p[PntPose.GRIP]
		_takes_home(p)
		p[PntPose.GRIP] = lerpf(grip, p[PntPose.GRIP], _ease(clampf((t - 0.42) / 0.55, 0.0, 1.0)))      # his far hand comes along the shaft
	return p


var _takes_home_in_air: bool = false


## The blow is over: whatever his body still does, the pencil sets out for his shoulder.
func _takes_home(p: PackedFloat32Array) -> void:
	homing = true
	var to := _idle()
	for i: int in [PntPose.AIM, PntPose.DEEP, PntPose.SLIDE, PntPose.PRESS, PntPose.PRESS + 1, PntPose.HAND_R, PntPose.HAND_R + 1, PntPose.HAND_R + 2, PntPose.GRIP, PntPose.BOTH, PntPose.LONG]:
		p[i] = to[i]


var _start: float = 6.0                    # steps of its wind-up
var _runs: bool = true


## One of his four strokes: a line of poses in time (PntFrogBlow).
func _strikes(name: String, phase: String, t: float, steps: int) -> PackedFloat32Array:
	var at_ := 0.0
	match phase:
		"startup":
			_start = steps
			at_ = t * steps - 0.5 - steps
		"active":
			_active = steps
			at_ = t * maxf(steps - 1.0, 1.0)
		_: at_ = _active - 1.0 + t * steps
	if phase == "startup" and _in == 0:
		_set_out = way_.arm if way_.arm != Vector3.ZERO else PntPose.way(_from[PntPose.AIM], _from[PntPose.DEEP])
	face = book[PntFrogBlow.shows(name, at_)].face
	var p := PntFrogBlow.pose(self, name, at_, _from, _start, _set_out)
	if name == "ferry" and at_ > 13.0:               # that was the great one
		face = "glad"
	if _sprints and _in < HIS_PLANTS.y:          # out of the run: the foot ahead comes down first, his body sinks onto it, then the other one
		var front := PntPose.FOOT_L if _from[PntPose.FOOT_L] > _from[PntPose.FOOT_R] else PntPose.FOOT_R
		for i in PntPose.size:
			var part := PntFrogBlow.part_of(i)
			if part <= 2:
				var over_ := HIS_PLANTS.x if part == 0 and i >= front and i < front + 5 else HIS_PLANTS.y
				p[i] = lerpf(_from[i], p[i], _ease(minf((_in + 1.0) / over_, 1.0)))
	if solve != null and PntFrogBlow.GUSTS.has(name) and at_ > -5.0 and at_ < 9.0:
		solve.gust = PntFrogBlow.GUSTS[name]
	if solve != null and name in PntFrogBlow.CRASHES:
		solve.strikes = smoothstep(-1.0, 0.0, at_) * (1.0 - smoothstep(3.0, 5.0, at_)) + smoothstep(11.5, 13.0, at_) * (1.0 - smoothstep(15.0, 18.0, at_))
	var strike: float = PntFrogBlow.STRIKES[name]
	var drawn: float = PntFrogBlow.DRAWN[name]
	if at_ > -strike and at_ <= drawn:
		smear = 1.0 + (at_ / strike if at_ <= 0.0 else at_ / drawn)
	elif name == "cross" and at_ > PntFrogBlow.SECOND.x and at_ <= PntFrogBlow.SECOND.z:       # his second line
		smear = 2.0 * inverse_lerp(PntFrogBlow.SECOND.x, PntFrogBlow.SECOND.z, at_)
	var home: float = PntFrogBlow.HOME[name]
	if phase == "recovery" and at_ > home:
		behind = true
		if at_ > home + (2.5 if _air else 0.0):
			face = "calm"                                            # it is done, and he is pleased
		if name == "ferry":
			face = "glad"
		p = PntPose.mix(p, get_pose("fall") if _air else _idle(), _ease(clampf((at_ - home) / 9.0, 0.0, 1.0)))
		_takes_home(p)
	return p


var _active: float = 3.0
var _sprints: bool = false                 # he strikes out of the run


func way(name: String, u: float) -> PackedFloat32Array:
	if not PntFrogBlow.has(name):
		return super(name, u)
	return PntFrogBlow.pose(self, name, (u - 1.0) * (float(PntFrogBlow.STRIKES[name]) if u <= 1.0 else float(PntFrogBlow.DRAWN[name])), _from, _start, _set_out)


func sweeps(name: String, after: bool) -> bool:
	return false if PntFrogBlow.has(name) else super(name, after)

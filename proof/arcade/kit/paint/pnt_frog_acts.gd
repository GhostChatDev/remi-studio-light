class_name PntFrogActs
extends RefCounted
## What Remi does besides running and fighting: his sticky feet on a wall, over a ledge, waddling and wading, his tongue, being hit and thrown and lying on his back like a beetle,
## his talk and the small things of life. PntFrogMoves asks does() for a move of the hero, talks() for his talk and lives() for what an act has on top of its poses.

const WADDLES: Vector2 = Vector2(0.64, 0.60)       # body heights in one round of his walk, and the part of it in which a foot stands
const LIFTS: Dictionary = {"walk": 0.075, "wade": 0.17}
const SPEAKS: int = 74                     # steps of one gesture
const KICKS: float = 0.42                  # how quickly he kicks on his back
const SCRIBBLES: Array[String] = ["oar", "map"]

var _far: float = 0.0
var _down: int = -1                        # steps since he hit the ground, beaten


## A move of the hero.
func does(m: PntFrogMoves, c: String, t: float, how: Dictionary) -> PackedFloat32Array:
	if c != "ko":
		_down = -1
	match c:
		"wall_slide": return _clings(m, float(how.get("wall", 0.15)))
		"climb": return _climbs(m, t, float(how.get("wall", 0.15)))
		"walk", "wade": return _waddles(m, c, t)
		"tongue": return _licks(m, t)
		"swing": return _dangles(m, float(m.said.get("hangs", 0.0)))
		"launched": return _flung(m, t)
		"beetle": return _on_back(m)
		"up": return _up(m, t)
		"snatched": return _snatched(m)
		"ko", "knockdown": return _beaten(m, how)
	return _hit(m, t)


const CLINGS: Vector4 = Vector4(1.00, 0.60, 0.33, 0.13)      # sticky feet on a wall, over his feet: far palm, near palm, far sole, near sole
const HIS_PADS: float = 0.030               # the thickness of what lies on the wall
const REGRIPS: int = 46                    # steps between two times that one of them lets go and takes hold again
const SLIPS: int = 17                      # steps from one small slip to the next
const HIS_BELLY: float = 0.190             # so far his hips stay from the wall
const PULLS_UP: Array = [[0.0, Vector3(-0.20, -0.67, 0)], [0.20, Vector3(-0.21, -0.50, 0)], [0.42, Vector3(-0.22, -0.24, 0)], [0.56, Vector3(-0.16, -0.05, 0)], [0.70, Vector3(-0.03, 0.09, 0)], [0.84, Vector3(0.09, 0.17, 0)], [1.0, Vector3(0.13, 0.19, 0)]]          # hips from the edge
const LEANS: Array = [[0.0, -8.0], [0.20, -2.0], [0.42, 10.0], [0.56, 44.0], [0.70, 76.0], [0.84, 48.0], [1.0, 16.0]]
const NODS: Array = [[0.0, -30.0], [0.42, -16.0], [0.70, 6.0], [1.0, -4.0]]
const FOOT_R: Array = [[0.0, Vector3(-0.030, -0.93, -84)], [0.05, Vector3(-0.030, -0.93, -84)], [0.12, Vector3(-0.09, -0.78, -50)], [0.20, Vector3(-0.030, -0.64, -84)], [0.44, Vector3(-0.030, -0.64, -84)], [0.58, Vector3(-0.26, -0.40, 20)], [0.70, Vector3(-0.42, -0.02, 70)], [0.75, Vector3(-0.50, 0.12, 96)], [0.88, Vector3(-0.16, 0.13, 50)], [1.0, Vector3(-0.02, 0.0, 0)]]          # ahead and up from the edge, and how his sole is turned: it walks up twice, then the frog kick, then it is under him
const FOOT_L: Array = [[0.0, Vector3(-0.030, -0.80, -84)], [0.22, Vector3(-0.030, -0.80, -84)], [0.30, Vector3(-0.09, -0.62, -50)], [0.37, Vector3(-0.030, -0.46, -84)], [0.52, Vector3(-0.030, -0.46, -84)], [0.62, Vector3(-0.28, -0.28, 20)], [0.72, Vector3(-0.44, -0.10, 70)], [0.77, Vector3(-0.52, 0.02, 96)], [0.88, Vector3(0.10, 0.16, 20)], [1.0, Vector3(0.34, 0.0, 0)]]


## His belly to the wall, both palms and both soles flat on it, his knees out, the pencil in his scarf along his back. He looks round to us. He holds; then he slips down.
func _clings(m: PntFrogMoves, wall: float) -> PackedFloat32Array:
	var p := m.get_pose("wall_slide")
	m.behind = true
	m.face = "keen" if m._in < 40 else "whoops"
	var n := m._in
	var hangs := smoothstep(38.0, 52.0, n)            # he hangs longer and longer on his arms, and slips
	var slip := hangs * 0.035 * (1.0 - pow(float(n % SLIPS) / SLIPS, 0.35))
	p[PntPose.HIPS] = wall - HIS_BELLY
	p[PntPose.HIPS + 1] += -0.075 * hangs + 0.022 * exp(-n * 0.13) * cos(n * 0.7) + 0.006 * sin(m.life * 0.10)      # the slap, and his soft belly goes on for a moment
	var turn_ := (n / REGRIPS) % 4
	var t := float(n % REGRIPS)
	var off := sin(PI * clampf((t - 24.0) / 12.0, 0.0, 1.0)) * (1.0 - hangs)       # one after the other lets go and takes hold again
	p[PntPose.FOOT_R] = wall - HIS_PADS - 0.07 * off * float(turn_ == 1)
	p[PntPose.FOOT_L] = wall - HIS_PADS - 0.07 * off * float(turn_ == 3)
	p[PntPose.FOOT_R + 1] = CLINGS.w + 0.07 * hangs + slip
	p[PntPose.FOOT_L + 1] = CLINGS.z + 0.07 * hangs - slip
	if m.solve != null:
		var s := m.solve
		s.slung = smoothstep(0.0, 6.0, n + 1.0)
		s.slung_stands = 0.24                    # nearly as upright as the wall
		s.gust += Vector3(-0.004, 0.034, 0.0) * hangs      # he slips down, his scarf stays up
		s.pins = {"l": [Vector3(wall - HIS_PADS - 0.06 * off * float(turn_ == 0), CLINGS.x + 0.10 * hangs + slip, -0.15), Vector3(0.0, 1.0, -0.35), Vector3.RIGHT],
			"r": [Vector3(wall - HIS_PADS - 0.06 * off * float(turn_ == 2), CLINGS.y + 0.05 * hangs - slip, 0.17), Vector3(0.0, 1.0, 0.45), Vector3.RIGHT]}
	return p


## Both palms lie on the edge from the first touch until his hips are over it. He swings a little on his long arms, walks up the wall with two steps, lies with his belly over the edge,
## kicks once as if he swam, and has his knees under him.
func _climbs(m: PntFrogMoves, t: float, wall: float) -> PackedFloat32Array:
	m.behind = true
	var edge := m._edge if m._edge != Vector2.INF else Vector2(wall, 1.0)
	var p := m.get_pose("hang")
	var hips: Vector3 = PntFrogRun.line(PULLS_UP, t, false)
	var bell := exp(-m._in * 0.055) * sin(m._in * 0.30) * float(t <= 0.0)          # what is left of his leap
	p[PntPose.HIPS] = edge.x + hips.x - 0.05 * maxf(bell, 0.0)
	p[PntPose.HIPS + 1] = edge.y + hips.y - 0.03 * exp(-m._in * 0.16) * cos(m._in * 0.5) * float(t <= 0.0)
	p[PntPose.LEAN] = PntFrogRun.line(LEANS, t, false) - 9.0 * maxf(bell, 0.0)
	p[PntPose.NOD] = PntFrogRun.line(NODS, t, false)
	for one: Array in [[PntPose.FOOT_R, FOOT_R], [PntPose.FOOT_L, FOOT_L]]:
		var q: Vector3 = PntFrogRun.line(one[1], t, false)
		p[one[0]] = edge.x + q.x - 0.10 * maxf(bell, 0.0) * float(m._in > 3)
		p[one[0] + 1] = edge.y + q.y
		p[one[0] + 3] = q.z
	m.face = "effort" if t > 0.0 or m._in < 16 else "keen"
	var over_ := PntMoves._ease(clampf((t - 0.84) / 0.16, 0.0, 1.0))
	p = PntPose.mix(p, m.get_pose("land"), over_)
	if m.solve != null:
		var s := m.solve
		s.slung = smoothstep(0.0, 6.0, m._in + 1.0) if t <= 0.0 else 1.0
		s.slung_at = lerpf(0.05, -0.62, smoothstep(0.70, 0.92, t))      # as he comes upright he heaves it up behind him, or its end would be in the ground
		if t < 0.78:
			for one: Array in [["r", 0.13], ["l", -0.13]]:
				s.pins[one[0]] = [PntFrogSolve.in_space(Vector2(edge.x + 0.022, edge.y + 0.004), one[1]), Vector3(1.0, 0.0, float(one[1]) * 1.6), Vector3.DOWN]
		PntPose.put(p, PntPose.HAND_L, PntPose.vec(p, PntPose.HAND_L).lerp(Vector3(0.24, -0.14, -0.14), clampf((t - 0.6) / 0.2, 0.0, 1.0)))
	return p


## Toes out, from one side to the other, his head stays behind; in water he lifts his feet high.
func _waddles(m: PntFrogMoves, c: String, t: float) -> PackedFloat32Array:
	if m._runs:
		_far += m._gone(t)
	var p := m.get_pose(c)
	m.behind = true
	m.face = "calm" if c == "walk" else "whoops"
	var u := fposmod(_far / WADDLES.x, 1.0)
	var reach := WADDLES.x * WADDLES.y * 0.5
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
		var v := fposmod(u + (0.0 if i == PntPose.FOOT_R else 0.5), 1.0)
		if v < WADDLES.y:
			p[i] = lerpf(reach, -reach, v / WADDLES.y)
			p[i + 1] = 0.0
			p[i + 3] = 34.0 * smoothstep(0.75, 1.0, v / WADDLES.y)
		else:
			var w := (v - WADDLES.y) / (1.0 - WADDLES.y)
			p[i] = lerpf(-reach, reach, w * w * (3.0 - 2.0 * w))
			p[i + 1] = float(LIFTS[c]) * sin(PI * w)
			p[i + 3] = lerpf(34.0, -22.0, w)
	var side := sin(TAU * (u + 0.05))
	p[PntPose.SIDE] += 7.0 * side
	p[PntPose.TIP] -= 9.0 * side
	p[PntPose.TILT] += 6.0 * sin(TAU * (u - 0.08))
	p[PntPose.HIPS + 1] += 0.022 * cos(TAU * 2.0 * (u - 0.05))
	p[PntPose.HIPS + 2] += 0.018 * side
	p[PntPose.HAND_L] += 0.05 * side
	return p


func _licks(m: PntFrogMoves, t: float) -> PackedFloat32Array:
	m.face = "tongue"
	m.behind = true
	var hold := m._standing("carry")
	var out := m.get_pose("lick")
	var u := PntMoves._ease(clampf(t / 0.24, 0.0, 1.0)) * (1.0 - PntMoves._ease(clampf((t - 0.62) / 0.38, 0.0, 1.0)))
	out[PntPose.LEAN] += 10.0 * smoothstep(0.35, 0.60, t) * -1.0
	return PntPose.mix(hold, out, u)


const TILTS: float = 64.0                  # degrees his head goes aside so that the tongue leaves by the corner of his mouth
## From his tongue he hangs like a drop: his mouth points along the tongue to the hook, his body hangs below his head and his legs come after it. Where the swing turns back he turns
## too, for there his speed is nothing: he looks at us just then.
func _dangles(m: PntFrogMoves, lean: float) -> PackedFloat32Array:
	m.face = "tongue"
	m.behind = true
	var p := m.get_pose("dangle")
	var a := deg_to_rad(lean)
	var still := float(m.said.get("still", 0.0))
	var goes := float(m.said.get("goes", 0.0))         # how quickly he swings, ahead of him
	still = maxf(still, smoothstep(27.0, 32.0, lean))    # past the lowest place the hook is behind him: he comes round to us, and is round when the swing turns back
	p[PntPose.YAW] = lerpf(26.0, 90.0, still)
	p[PntPose.LOOK] = lerpf(8.0, 90.0, still)
	p[PntPose.TILT] = TILTS * still * (1.0 - smoothstep(40.0, 80.0, absf(lean))) * signf(lean)
	p[PntPose.NOD] = lerpf(clampf(-(84.0 + lean), -152.0, -14.0), -20.0, still)       # his snout goes where the tongue goes
	p[PntPose.LEAN] = -lean * 0.6 - goes * 10.0
	p[PntPose.HIPS] = sin(a) * 0.30 - goes * 0.05
	p[PntPose.HIPS + 1] += 0.18 * (1.0 - cos(a))
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
		p[i] += sin(a) * 0.55 - goes * 0.18 + 0.03 * sin(m.life * 0.2 + i)
		p[i + 1] += 0.30 * (1.0 - cos(a)) + absf(goes) * 0.05
	PntPose.put(p, PntPose.HAND_L, Vector3(0.10 - goes * 0.12 + sin(a) * 0.10, -0.20 + absf(goes) * 0.05, -0.22))
	if m.solve != null:                          # his pencil is in his scarf; both arms trail
		m.solve.slung = smoothstep(0.0, 6.0, m._in + 1.0)
		m.solve.loose = Vector3(0.12 - goes * 0.14 + sin(a) * 0.10, -0.21 + absf(goes) * 0.06, 0.24)
	return p


## Light: his head goes back and one foot up. Heavy: he folds round it. From behind: his head stays behind. In the air: arms and legs fly.
func _hit(m: PntFrogMoves, t: float) -> PackedFloat32Array:
	m.face = "ouch"
	m.behind = true
	var first := "hurt_fold" if m.hurt_high < 0.62 else "hurt"
	var then := "hurt_b"
	if m.hurt_way > 0.0:
		first = "hurt_back"
		then = "hurt_back_b"
	if m._in <= 1:
		_flies = float(m._air)
	elif m._runs:
		_flies = move_toward(_flies, float(m._air), 0.055)         # he comes down out of it, not from one picture to the next
	var fly := m.get_pose("hurt_air")
	fly[PntPose.HAND_L + 1] += 0.05 * sin(m._in * 0.6)
	fly[PntPose.FOOT_L] += 0.05 * sin(m._in * 0.45)
	fly = PntPose.mix(fly, m.get_pose("fall"), PntMoves._ease(clampf((t - 0.28) / 0.72, 0.0, 1.0)))
	if _flies >= 1.0:
		return fly
	var p := PntPose.mix(m.get_pose(first), m.get_pose(then), PntMoves._ease(clampf((t - 0.16) / 0.46, 0.0, 1.0)))
	p[PntPose.HIPS + 1] += 0.10 * sin(PI * clampf(t / 0.34, 0.0, 1.0))      # a frog hops back from it
	if t < 0.34:
		p[PntPose.FOOT_R + 1] += 0.09 * sin(PI * t / 0.34)
		p[PntPose.FOOT_L + 1] += 0.09 * sin(PI * t / 0.34)
	p = PntPose.mix(p, m._idle(), PntMoves._ease(clampf((t - 0.66) / 0.34, 0.0, 1.0)))
	return PntPose.mix(p, fly, PntMoves._ease(_flies)) if _flies > 0.0 else p


func _flung(m: PntFrogMoves, t: float) -> PackedFloat32Array:
	m.face = "frightened"
	var p := m.get_pose("flung")
	p[PntPose.TUMBLE] = lerpf(-8.0, -84.0, smoothstep(0.0, 1.0, t))          # over backwards, all of him
	p[PntPose.HAND_L + 1] += 0.06 * sin(m._in * 0.55)
	p[PntPose.FOOT_R] += 0.07 * sin(m._in * 0.42)
	p[PntPose.FOOT_L] += 0.07 * sin(m._in * 0.42 + 2.4)
	return p


const ON_BACK: float = -121.0              # degrees he lies turned over: his crown on the ground, his belly up
const ROCKS: float = 23.0                  # steps of one rocking


## Like a beetle: belly up, the world upside down, all four paddle one after the other, the pencil lies beside him. He rocks, and rocks more.
func _on_back(m: PntFrogMoves) -> PackedFloat32Array:
	m.face = "squeezed" if m._in < 9 else ("whoops" if m._in / 26 % 2 == 0 else "effort")
	var p := m.get_pose("on_back")
	var into := smoothstep(2.0, 12.0, m._in)
	var bounce := 0.10 * absf(sin(m._in * 0.24)) * exp(-m._in * 0.13)
	p[PntPose.REST] = 1.0 if bounce < 0.004 else 0.0
	p[PntPose.HIPS + 1] += bounce
	p[PntPose.TUMBLE] = ON_BACK + (5.0 + 9.0 * smoothstep(16.0, 46.0, m._in)) * sin(TAU * m._in / ROCKS) * into
	p[PntPose.DROP] = smoothstep(0.0, 13.0, m._in + 1.0)
	var a := m._in * KICKS
	for one: Array in [[PntPose.FOOT_R, 0.0, 0.13], [PntPose.FOOT_L, PI, 0.13], [PntPose.HAND_L, PI * 0.5, 0.10]]:
		p[one[0]] += float(one[2]) * sin(a + float(one[1])) * into
		p[one[0] + 1] += float(one[2]) * cos(a + float(one[1])) * into
	if m.solve != null:
		m.solve.loose = Vector3(0.27, 0.06, 0.24) + Vector3(sin(a + PI * 1.5), cos(a + PI * 1.5), 0.0) * 0.10 * into
	p[PntPose.TILT] += 9.0 * sin(TAU * m._in / ROCKS - 0.8) * into
	return p


## With the last swing he rolls up over his seat onto his toes, and has the pencil again.
func _up(m: PntFrogMoves, t: float) -> PackedFloat32Array:
	m.face = "effort" if t < 0.7 else "keen"
	var back := m.get_pose("on_back")
	var feet := m.get_pose("on_feet")
	var u := PntMoves._ease(clampf((t - 0.10) / 0.62, 0.0, 1.0))
	var p := PntPose.mix(back, feet, u)
	p[PntPose.TUMBLE] = lerpf(ON_BACK - 14.0 * sin(PI * clampf(t / 0.3, 0.0, 1.0)), 0.0, u)
	p[PntPose.REST] = 1.0 - smoothstep(0.55, 0.75, t)
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
		p[i + 1] = maxf(p[i + 1], 0.0) + 0.06 * sin(PI * u)
	p[PntPose.DROP] = 1.0 - smoothstep(0.30, 0.60, t)
	var heaves := smoothstep(0.36, 1.0, t)       # he has it by the end, and heaves it up before him and over onto his shoulder
	p[PntPose.AIM] = lerpf(4.0, feet[PntPose.AIM], heaves)
	p[PntPose.DEEP] = lerpf(0.0, feet[PntPose.DEEP], heaves)
	p[PntPose.PRESS] = feet[PntPose.PRESS] * smoothstep(0.8, 1.0, t)
	if m.solve != null and t < 0.6:
		m.solve.loose = Vector3(0.27, 0.06, 0.24).lerp(Vector3(0.10, -0.20, 0.26), clampf(t / 0.6, 0.0, 1.0))
	return p


func _snatched(m: PntFrogMoves) -> PackedFloat32Array:
	m.face = "frightened"
	var p := m.get_pose("caught_up")
	var a := m._in * 0.38
	p[PntPose.FOOT_R] += 0.12 * sin(a)
	p[PntPose.FOOT_R + 1] += 0.09 * cos(a)
	p[PntPose.FOOT_L] += 0.12 * sin(a + PI)
	p[PntPose.FOOT_L + 1] += 0.09 * cos(a + PI)
	p[PntPose.HAND_L] += 0.12 * sin(a * 0.7)
	p[PntPose.SIDE] += 9.0 * sin(a * 0.35)
	p[PntPose.LEAN] += 11.0 * sin(a * 0.35 + 1.0)
	return p


## It is over: his knees give way, he sits down, and his head sinks.
func _beaten(m: PntFrogMoves, how: Dictionary) -> PackedFloat32Array:
	m.face = "hurt"
	if how.get("air", false):
		_down = 0
		return _flung(m, minf(m._in / 24.0, 1.0))
	if _down <= 0:
		_fell = m._last.duplicate()
	_down = maxi(_down, 0) + (1 if m._runs else 0)
	var knees := m.get_pose("beaten_1")
	var sits := m.get_pose("beaten_2")
	if _down > 26:
		m.face = "sad"
	var p := PntPose.mix(m.get_pose("hurt_b"), knees, PntMoves._ease(minf(_down / 10.0, 1.0)))
	p = PntPose.mix(p, sits, PntMoves._ease(clampf((_down - 8) / 12.0, 0.0, 1.0)))
	p[PntPose.HIPS + 1] += 0.05 * absf(sin((_down - 20) * 0.34)) * exp(-(_down - 20) * 0.16) if _down > 20 else 0.0
	p[PntPose.NOD] -= 22.0 * (1.0 - smoothstep(24.0, 60.0, _down))
	p[PntPose.CRUNCH] -= 3.0 * sin(m.life * 0.05)
	if not _fell.is_empty() and _down < 14:                # out of the air he comes over his seat, not in one picture
		p = PntPose.mix(_fell, p, PntMoves._ease(clampf(_down / 14.0, 0.0, 1.0)))
	return p


var _fell: PackedFloat32Array = []
var _flies: float = 0.0                    # 1: a blow has him in the air


## Four gestures: he offers it, throws it up, means himself, points ahead. Between them he waits.
func talks(m: PntFrogMoves) -> PackedFloat32Array:
	var stand := m._standing("stand")
	var n := m.life / SPEAKS
	var t := float(m.life % SPEAKS) / SPEAKS
	var g := m.get_pose("talk_%d" % [1 + n % 4])
	g[PntPose.HAND_L + 1] += 0.025 * sin(m.life * 0.33)
	g[PntPose.NOD] += 4.0 * sin(m.life * 0.24)
	m.face = "keen" if n % 4 == 1 else "talking"
	return PntPose.mix(stand, g, PntMoves._ease(clampf(t / 0.16, 0.0, 1.0)) * (1.0 - PntMoves._ease(clampf((t - 0.76) / 0.24, 0.0, 1.0))))


## For what wants both hands he pushes his pencil through his scarf behind him, or lays it into the grass; what the near hand does then.
const PUTS_BY: Dictionary = {"drink": Vector3(0.23, 0.13, 0.12), "lamp_up": Vector3(0.03, -0.17, 0.27), "listen": Vector3(-0.13, 0.16, 0.29), "laugh": Vector3(0.18, -0.12, 0.17), "shake": Vector3(-0.02, 0.02, 0.36),
	"stretch": Vector3(-0.05, 0.50, 0.29), "light_lamp": Vector3(0.05, -0.16, 0.26), "mote": Vector3(0.10, -0.16, 0.24), "sit": Vector3(0.20, -0.13, 0.20), "sleep": Vector3(0.17, -0.12, 0.17)}
const INTO_THE_GRASS: Array[String] = ["sit", "sleep"]


func _puts_by(m: PntFrogMoves, p: PackedFloat32Array, t: float) -> void:
	if not PUTS_BY.has(m.act) or m.solve == null:
		return
	if m.act in INTO_THE_GRASS:                   # upright before him first, and from there it falls over
		var falls := smoothstep(20.0, 36.0, t)
		p[PntPose.HAND_R] += 0.22 * smoothstep(4.0, 18.0, t)         # away from his face first
		if falls > 0.0:
			p[PntPose.DROP] = falls
			p[PntPose.BOTH] = 0.0
			m.solve.loose = PntPose.vec(p, PntPose.HAND_R).lerp(PUTS_BY[m.act], falls)
		return
	var by := smoothstep(0.0, 14.0, t + 1.0)
	var carry := m._standing("carry")
	for i: int in [PntPose.HAND_R, PntPose.HAND_R + 1, PntPose.HAND_R + 2, PntPose.AIM, PntPose.DEEP, PntPose.SLIDE, PntPose.PRESS]:
		p[i] = carry[i]
	p[PntPose.BOTH] = 0.0
	var hand: Vector3 = PUTS_BY[m.act]
	if m.act == "stretch":
		var down := smoothstep(66.0, 88.0, t)
		hand = hand.lerp(Vector3(0.10, -0.18, 0.24), down) + Vector3(-0.14, 0.0, 0.06) * (sin(PI * down) + sin(PI * by))
	m.solve.loose = (carry_hand(carry)).lerp(hand, by)
	m.solve.slung = by
	m.solve.slung_at = SLUNG_STANDING
	m.solve.slung_stands = -0.10


func carry_hand(p: PackedFloat32Array) -> Vector3:
	return PntPose.vec(p, PntPose.HAND_R)


const SLUNG_STANDING: float = -0.24         # higher than when he climbs, or its end would be in the ground


## What moves in an act by itself.
func lives(m: PntFrogMoves, p: PackedFloat32Array) -> PackedFloat32Array:
	var t := float(m.act_t)
	var on := smoothstep(0.0, 18.0, t)
	_puts_by(m, p, t)
	match m.act:
		"oar", "map":
			if m.face == "doodle":                # the point goes over the ground, his head goes along
				p[PntPose.AIM] += 5.0 * sin(t * 0.34) + 2.5 * sin(t * 0.83)
				p[PntPose.DEEP] += 6.0 * sin(t * 0.21)
				p[PntPose.HAND_R] += 0.018 * sin(t * 0.34)
				p[PntPose.TILT] += 5.0 * sin(t * 0.045)
		"mote":
			if m.act_t < 58:                          # his eyes and his nose go after it
				p[PntPose.LOOK] += 20.0 * sin(t * 0.13) * on
				p[PntPose.NOD] += 9.0 * sin(t * 0.21) * on
		"laugh":
			p[PntPose.HIPS + 1] += 0.010 * absf(sin(t * 0.55))
		"shake":
			if m.act_t < 38:
				var much := smoothstep(6.0, 13.0, t) * (1.0 - smoothstep(28.0, 38.0, t))         # from his head down to his hips, and the scarf last
				p[PntPose.LOOK] += 46.0 * sin(t * 0.85) * much
				p[PntPose.TILT] += 14.0 * sin(t * 0.85 - 0.5) * much
				p[PntPose.TWIST] += 30.0 * sin(t * 0.85 - 1.0) * much
				p[PntPose.YAW] += 16.0 * sin(t * 0.85 - 2.0) * much
				p[PntPose.HIPS] += 0.020 * sin(t * 0.85 - 2.0) * much
				p[PntPose.HAND_L] += 0.08 * sin(t * 0.85 - 1.0) * much
				if m.solve != null:
					m.solve.gust += Vector3(0.06 * sin(t * 0.85 - 2.6), 0.010, 0.05 * cos(t * 0.85 - 2.6)) * much
		"afraid":
			p[PntPose.HIPS] += 0.0035 * sin(t * 1.25)
			p[PntPose.LOOK] += 14.0 * sin(t * 0.07)
		"sleep":
			var breath := sin(t * 0.052)
			p[PntPose.CRUNCH] -= 11.0 * breath * on             # his belly rises and falls
			p[PntPose.HIPS + 1] += 0.010 * breath * on
			p[PntPose.NOD] -= 5.0 * breath * on
			var dreams := exp(-pow((fposmod(t, 96.0) - 70.0) / 5.0, 2.0)) * float(t > 50.0)      # one foot hops in his dream
			p[PntPose.FOOT_L + 3] += 26.0 * dreams * absf(sin(t * 0.9))
			p[PntPose.FOOT_L] += 0.02 * dreams * sin(t * 0.9)
		"lamp_up":
			p[PntPose.LOOK] += 16.0 * sin(t * 0.04)
		"drink":
			if m.face == "gulp":                    # three gulps
				p[PntPose.NOD] -= 7.0 * maxf(sin(t * 0.42), 0.0)
				p[PntPose.CRUNCH] -= 4.0 * maxf(sin(t * 0.42 - 0.8), 0.0)
		"listen":
			p[PntPose.HAND_L] += -0.06 * exp(-pow((t - 14.0) / 5.0, 2.0))         # his hand goes round his eye, not over it
			p[PntPose.HAND_L + 1] += -0.06 * exp(-pow((t - 14.0) / 5.0, 2.0))
			p[PntPose.NOD] += 5.0 * maxf(sin(t * 0.13), 0.0) * on
	return p

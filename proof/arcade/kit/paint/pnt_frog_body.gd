class_name PntFrogBody
extends PntBody
## The body "frog" in the picture of a game, and his face: eyes that roll in their lids and blink one after the other, a mouth that opens from cheek to cheek, a throat that swells.
## The window through which he is painted goes along with him and his long pencil, so it can be small and the picture stays sharp: `WINDOW` body heights, never more.

const WINDOW: Vector2 = Vector2(2.685, 2.709)
const WIDEST: float = 1.22                  # with his pencil high over his head or far behind him it opens so much wider at most: the same picture, a little softer for a moment
const HIS_SHARP: float = 0.93              # of what others have: his window is large, and all his pictures together stay under 24 MB
const HIS_EDGE: float = 0.07                   # body heights that stay free round him
const HIS_TOWARDS_US: float = 0.62             # how much he looks out of the picture instead of only ahead: both eyes can be read, also from the side
const HIS_ROLLS: float = 34.0                  # degrees an eye turns out of its rest at most
const HIS_SECOND_EYE: int = 6                  # steps the far eye blinks after the near one

const HIS_LIDS_TURN: float = 0.62              # so much of that turn his lids go along, so the open eye is round for us too
const HIS_MOUTH_TURNS: float = 88.0            # degrees he looks away from us at which his mouth is slid round to our side all the way

## up, low: degrees over the middle of the eye at which the edge of each lid stands (at rest 80 and -72: a thin line on the rim; when both are the same it is shut, and the
## line it leaves is bent up if that is above 0). tilt: the inner ends of the upper lids go down. near: other numbers for the near eye. gaze: [ahead, up]. dark: how large
## the dark of the eye is made. The rest are the shapes of his mouth; with none of them he smiles, that is how he is made.
const MOODS: Dictionary = {
	"calm": {},
	"keen": {"up": 84.0, "low": -60.0, "smile": 1.0, "open": 0.50, "gaze": [0.12, 0.05]},
	"glad": {"up": 40.0, "low": 40.0, "smile": 1.0, "open": 0.92, "bow": 1.0},
	"proud": {"up": 50.0, "low": -44.0, "near": [30.0, -34.0], "tilt": 7.0, "smirk": 1.0, "gaze": [0.15, 0.18], "throat": 0.35},
	"effort": {"up": 36.0, "low": -28.0, "tilt": 22.0, "smile": 0.80, "smirk": 0.45, "grit": 0.70, "small": 0.16, "gaze": [0.15, 0.0]},
	"hurt": {"up": 30.0, "low": -26.0, "tilt": -14.0, "near": [9.0, 9.0], "bow": 0.7, "frown": 0.80, "open": 0.55, "grit": 0.7, "small": 0.5},
	"ouch": {"up": 7.0, "low": 7.0, "near": [9.0, 9.0], "bow": -0.9, "tilt": -16.0, "frown": 0.75, "grit": 1.1, "round": 0.42, "open": 0.10, "small": 0.3},
	"worried": {"up": 66.0, "low": -56.0, "tilt": -24.0, "frown": 0.62, "grit": 1.0, "round": 0.22, "small": 0.30, "gaze": [0.0, 0.40]},
	"sad": {"up": 46.0, "low": -40.0, "tilt": -28.0, "frown": 0.80, "round": 0.55, "grit": 0.30, "gaze": [0.0, -0.45], "trembles": 1.0},
	"angry": {"up": 40.0, "low": -40.0, "tilt": 30.0, "frown": 0.90, "smirk": 0.55, "small": 0.40},
	"surprised": {"up": 90.0, "low": -84.0, "round": 0.95, "open": 0.50, "small": 0.50},
	"whoops": {"up": 90.0, "low": -84.0, "round": 0.74, "open": 0.66, "small": 0.35},
	"frightened": {"up": 92.0, "low": -86.0, "tilt": -8.0, "frown": 0.95, "grit": 1.3, "open": 0.36, "small": 1.0},
	"tongue": {"up": 70.0, "low": -56.0, "open": 0.80, "round": 0.55, "gaze": [0.35, 0.10], "small": 0.1},
	"yawn": {"up": 8.0, "low": 8.0, "open": 1.15, "round": 0.40, "bow": 0.6}, "sleepy": {"up": 22.0, "low": -44.0, "gaze": [0.0, -0.3]}, "squeezed": {"up": 10.0, "low": 10.0, "grit": 0.8, "frown": 0.4, "bow": 0.8},
	"gulp": {"up": 6.0, "low": 6.0, "smile": 0.4, "round": 0.4, "bow": 0.7, "throat": 0.9}, "doodle": {"up": 58.0, "low": -58.0, "smirk": 0.9, "gaze": [0.15, -0.55]},
	"surprised_soft": {"up": 88.0, "low": -76.0, "smile": 0.3, "open": 0.14}, "talking": {"open": 0.30, "smile": 0.35}, "shout": {"up": 58.0, "low": -50.0, "tilt": 20.0, "open": 1.10, "smile": 0.7, "small": 0.10}, "sleep": {"up": -14.0, "low": -14.0, "smile": 0.2, "bow": 0.8},
}
const HIS_USUAL: Dictionary = {"up": 80.0, "low": -72.0, "tilt": 0.0, "small": 0.0, "open": 0.0, "smile": 0.0, "frown": 0.0, "round": 0.0, "grit": 0.0, "smirk": 0.0, "throat": 0.0, "bow": 0.0}

var _m: Dictionary = {}                    # the face now
var _near: Vector2 = Vector2(80.0, -72.0)
var _gaze: Vector2 = Vector2.ZERO


func dress(of: PntFigure, how_tall: float) -> void:
	drawn = 0.0
	sharp = HIS_SHARP
	super(of, how_tall)
	solve = PntFrogSolve.new(of)
	cloth = PntFrogCloth.new(of)
	if not cut.has_area():
		room = Rect2(Vector2(-WINDOW.x * 0.5, -1.7), WINDOW)
	_px = 0.0
	_measure()
	_show.set_shader_parameter("clear", 1.0)      # the brush goes softly over his face at any size
	_paint_face.set_shader_parameter("open_face", 0.20)
	show_pose(PntPose.rest(), "calm", 1.0)


func show_pose(p: PackedFloat32Array, face_: String, quick: float = 0.3) -> void:
	if solve is PntFrogSolve:
		solve.pose(p)
		mood = face_
		redraw(quick)


func redraw(quick: float = 0.3) -> void:
	super(quick)
	if not cut.has_area():
		_follow_him()


func _measure() -> void:
	var was := _px
	if not cut.has_area():
		room.size = WINDOW
	super()
	if was != _px:
		_wide = 1.0
	if not cut.has_area():
		room.size = WINDOW * _wide
	_show.set_shader_parameter("clear", 1.0)


## All that is drawn of him, in body heights round his feet, y down.
func covers() -> Rect2:
	var out := Rect2(PntSolve.seen(solve.spot[0]), Vector2.ZERO)
	var ends := fig.weapon_ends()
	var w: int = fig.id.weapon
	for e: float in [ends.x, ends.y]:
		out = out.merge(Rect2(PntSolve.seen(solve.spot[w] + solve.turn[w] * Vector3(0, e * solve.size[w], 0)), Vector2.ZERO).grow(0.05))
	out = out.merge(Rect2(PntSolve.seen((solve as PntFrogSolve).point()), Vector2.ZERO).grow(0.05))          # it bends
	out = out.merge(Rect2(PntSolve.seen(solve.spot[fig.id.head] + solve.turn[fig.id.head] * Vector3(0, 0.15, 0)), Vector2.ZERO).grow(0.29))
	for s: String in ["l", "r"]:
		out = out.merge(Rect2(PntSolve.seen(solve.spot[fig.id["hand_" + s]]), Vector2.ZERO).grow(0.14))
		out = out.merge(Rect2(PntSolve.seen(solve.spot[fig.id["toes_" + s]]), Vector2.ZERO).grow(0.20))
		out = out.merge(Rect2(PntSolve.seen(solve.spot[fig.id["shin_" + s]]), Vector2.ZERO).grow(0.08))
	for c in cloth.chains:
		var b := c.bones[-1]
		out = out.merge(Rect2(PntSolve.seen(solve.spot[b] + solve.turn[b] * (fig.tip[b] - fig.at[b])), Vector2.ZERO).grow(0.06))
	return out


const HIS_NARROWS: float = 0.02
var _wide: float = 1.0


## The window stays where it is until he would leave it; then it goes so far that he is in it again, by whole px, so that the grain of the brush stands still.
func _follow_him() -> void:
	var b := covers().grow(HIS_EDGE)
	var wants := clampf(maxf(b.size.x / WINDOW.x, b.size.y / WINDOW.y), 1.0, WIDEST)
	var was := _wide
	_wide = maxf(wants, _wide - HIS_NARROWS)
	room.size = WINDOW * _wide
	var fine := _px / _wide
	var at := room.position
	for i in 2:
		if b.size[i] > room.size[i]:
			at[i] = b.get_center()[i] - room.size[i] * 0.5
		else:
			at[i] = clampf(at[i], b.end[i] - room.size[i], b.position[i])
	at = (at * fine).round() / fine
	if at.is_equal_approx(room.position) and was == _wide:
		return
	room.position = at
	var real := Vector2(view.size) / fine
	var k := _camera.near / PntSolve.NEAR
	_camera.size = real.x * k
	paper.scale = Vector2(facing, 1.0) * tall / fine
	_camera.position.x = 0.0                      # the one who looks stays before him: only the frame goes, so what is near does not swim, and PntSolve.seen() stays true
	_camera.frustum_offset = Vector2((at.x + real.x * 0.5) * k, (-(at.y + real.y * 0.5) - PntSolve.EYE) * k)
	paper.position = Vector2(at.x * facing, at.y) * tall


## One eye blinks, then the other. -> 0 open, 1 shut
func _blink(far: bool) -> float:
	if not blinks or mood in ["effort", "frightened", "glad"]:
		return 0.0
	var t := (steps + _nth * 67 % 151) % 197 - (HIS_SECOND_EYE if far else 0)
	return sin(PI * (t + 0.5) / BLINK_STEPS) if t >= 0 and t < BLINK_STEPS else 0.0


func _look(quick: float) -> void:
	if _face == null or not solve is PntFrogSolve:
		return
	var s := solve as PntFrogSolve
	var goal: Dictionary = MOODS.get(mood, {})
	for k: String in HIS_USUAL:
		var to: float = goal.get(k, HIS_USUAL[k])
		if talks and k == "open":
			to = maxf(to, 0.24 + 0.30 * sin(steps * 0.47) * sin(steps * 0.171 + 1.0))
		if k == "grit" and goal.has("trembles"):          # his lower lip
			to += 0.45 * sin(steps * 0.9) * smoothstep(-0.2, 0.5, sin(steps * 0.05))
		_m[k] = lerpf(_m.get(k, HIS_USUAL[k]), to, quick)
	var near: Array = goal.get("near", [goal.get("up", HIS_USUAL.up), goal.get("low", HIS_USUAL.low)])
	_near = _near.lerp(Vector2(near[0], near[1]), quick)
	var way: Array = goal.get("gaze", [0.0, 0.0])
	_gaze = _gaze.lerp(Vector2(way[0], way[1]) + gaze, minf(quick, 0.5))
	var us := s.trunk.inverse() * Vector3.BACK      # where we are, as he sees it: whoever draws a face from the side turns its mouth to the one who looks
	_m["aside"] = clampf(rad_to_deg(atan2(-us.x, maxf(us.z, 0.0))) / HIS_MOUTH_TURNS, 0.0, 1.0)
	for i in fig.shapes.size():
		_face.set_blend_shape_value(i, clampf(_m.get(fig.shapes[i], 0.0), 0.0, 1.3))
	var t: int = fig.id.throat                    # the bubble under his chin
	var full := clampf(s.throat + _m.throat, 0.0, 1.3)
	var big := 1.0 + 1.25 * full
	_skeleton.set_bone_pose(t, Transform3D(solve.turn[t] * Basis.from_scale(Vector3(lerpf(1.0, big, 0.55), big, lerpf(1.0, big, 0.8))), solve.spot[t] + solve.turn[t] * Vector3(0, 0.004, 0.034) * full))
	var lids: Array = fig.marks.lids
	var h := s.trunk
	var want := (h.z + Vector3(0, 0, HIS_TOWARDS_US) + h.y * _gaze.y * 0.8 + Vector3(_gaze.x * 0.5, 0, 0)).normalized()
	for e: String in ["l", "r"]:
		var b: int = fig.id["eye_" + e]
		var z := (fig.tip[b] - fig.at[b]).normalized()
		var own := (h * z).normalized()
		var off := own.angle_to(want)
		var roll := Basis(own.cross(want).normalized(), minf(off, deg_to_rad(HIS_ROLLS))) if off > 0.001 else Basis.IDENTITY
		var here := solve.turn[fig.id.head] * h.inverse()              # his squash
		_put("eye_" + e, here * roll * h)
		_put("glint_" + e, here * Basis(Quaternion.IDENTITY.slerp(roll.get_rotation_quaternion(), 0.94)) * h)
		var lids_go := Basis(Quaternion.IDENTITY.slerp(roll.get_rotation_quaternion(), HIS_LIDS_TURN))
		var shut := _blink(e == "l")
		var up: float = _near.x if e == "r" else _m.up
		var low: float = _near.y if e == "r" else _m.low
		up = lerpf(up + _gaze.y * 12.0, -14.0, shut)
		low = lerpf(low, -14.0, shut)
		var x := Vector3.UP.cross(z)
		var tilt := Basis(z, deg_to_rad(float(_m.tilt) * (1.0 - shut) * (-1.0 if e == "r" else 1.0)))
		_put("lid_" + e, here * lids_go * h * tilt * Basis(x, deg_to_rad(float(lids[0]) - up)))
		_put("low_" + e, here * lids_go * h * Basis(x, deg_to_rad(float(lids[1]) - low)))
	var at := PntSolve.seen(solve.carried("head", Vector3(0, 0.80, 0.10)))
	_show.set_shader_parameter("face", Vector3((at.x - room.position.x) / room.size.x, (at.y - room.position.y) / room.size.y, 0.27 / room.size.y))


func _put(bone: String, turned: Basis) -> void:
	var b: int = fig.id[bone]
	_skeleton.set_bone_pose(b, Transform3D(turned, solve.spot[b]))

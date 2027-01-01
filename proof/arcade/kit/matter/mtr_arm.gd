class_name MtrArm
extends RefCounted
## Where the arm of a hero is, whatever he wears, and the arm alone to be painted once more. MtrHand asks here; a game has to ask only for a hero of its own.
##   MtrArm.who_wears(hero) -> {"kind": "figure", "sheet" or "", "node": what he wears}
##   MtrArm.of_figure(body, "r", tall)     a painted figure (kit paint): read from its bones
##   MtrArm.of_sheet(skin)                 a baked sheet (kit sprite: the heroes of side-action, castle, duel): its points know hand, neck and hip; "elbow" and "wrist" too, if somebody wrote them
##                                         down. If not, the elbow is found as one finds it in a drawing: two bones of one length between shoulder and hand, and it points down and back
## Answers are the points of MtrRules, px from his feet, as he looks now.

const FROM_US: float = 0.035               # body heights the fist has to be behind the chest until blade and arm are painted behind him
const FIST: float = 0.85                   # parts of the way from the wrist to the knuckles: the middle of the fist
const BONE: float = 0.1625                 # body heights: upper arm, and forearm, of a hero on a sheet
const SHOULDER: Vector2 = Vector2(0.0625, 0.0875)        # body heights from the neck down along his trunk, and to his back
const SHEET_FIST: float = 0.025            # body heights the middle of his fist lies beyond the point "hand"
const SHEET_FACE: Vector2 = Vector2(0.04, 0.01)          # body heights from the point "head" to the middle of his face
const PARTS: String = "lower hand fingers tips thumb"    # the bones whose skin is forearm and hand
const CUFF: float = 2.1                    # times the breadth of his forearm: what stands off farther is the open end of a wide sleeve. The arm comes out of that, and the sleeve stays cloth
const CUFF_TO: float = 0.6                 # so far along the forearm (0 elbow, 1 wrist) such a one may reach; a longer one turns with the arm
const SKIN: float = 1.3                    # times that breadth: deep in the sleeve only what lies nearer is the arm itself
const MOUTH: float = 0.30                  # parts of the forearm behind the end of the sleeve where one still looks into it: there all but the cloth that stands off is the arm

static var _cut: Dictionary = {}           # mesh of a figure -> its two arms


static func who_wears(on: Node2D) -> Dictionary:
	for node: Variant in [on, on.get("skin")]:
		if not node is Node2D:
			continue
		var body: Variant = node.get("body")
		if body is Object and body.get("solve") != null:
			return {"kind": "figure", "node": node}
		if node.get("sheet") is Object and node.get("shown") is Dictionary and body is CanvasItem:
			return {"kind": "sheet", "node": node}
	return {"kind": "", "node": on}


static func of_figure(body: Object, side: String, tall: float) -> Dictionary:
	var bones: Object = body.get("solve")
	var looks: float = body.get("facing")
	var joint := func(bone: String) -> Vector3: return bones.call("place", bone)
	var flat := func(p: Vector3) -> Vector2:
		var v: Vector2 = bones.call("seen", p)
		return Vector2(v.x * looks, v.y) * tall
	var elbow: Vector3 = joint.call("lower_" + side)
	var wrist: Vector3 = joint.call("hand_" + side)
	var fist := wrist.lerp(joint.call("fingers_" + side), FIST)
	var ahead := elbow.direction_to(wrist)
	var points := {"shoulder": flat.call(joint.call("upper_" + side)), "elbow": flat.call(elbow), "wrist": flat.call(wrist), "fist": flat.call(fist)}
	points["reach"] = ((flat.call(wrist + ahead) as Vector2) - (points.wrist as Vector2))
	points["toward"] = maxf(ahead.z, 0.0)
	points["behind"] = (joint.call("chest") as Vector3).z > fist.z + FROM_US
	var marks: Dictionary = (body.get("fig") as Object).get("marks")
	if marks.has("eye") and marks.has("mouth"):
		var middle := Vector3(0.0, marks.eye[1] + marks.mouth[1], marks.eye[2] + marks.mouth[2]) * 0.5
		points["face"] = flat.call(bones.call("carried", "head", middle))
	return points


## Body height of a hero on a sheet, px.
static func sheet_tall(skin: Node2D) -> float:
	var t := float((skin.get("sheet") as Object).get("height_px"))
	return t if t > 0.0 else 80.0


## {} when this sheet has no points, or has not these.
static func of_sheet(skin: Node2D) -> Dictionary:
	var now: Dictionary = skin.get("shown")
	var p: Dictionary = (skin.get("sheet") as Object).call("points", now.clip, now.phase, now.t) if now.has("clip") else {}
	if not p.has_all(["hand", "neck", "hip"]):
		return {}
	var tall := sheet_tall(skin)
	var hand: Vector2 = p.get("wrist", p.hand)
	var down := (p.neck as Vector2).direction_to(p.hip)
	var shoulder: Vector2 = p.neck + (down * SHOULDER.x + down.orthogonal() * -SHOULDER.y) * tall
	var elbow: Vector2 = p.get("elbow", MtrRules.elbow(shoulder, hand, BONE * tall, BONE * tall))
	var out := {"shoulder": shoulder, "elbow": elbow, "wrist": hand, "fist": hand + elbow.direction_to(hand) * SHEET_FIST * tall}
	if p.has("head"):
		out["face"] = p.head + SHEET_FACE * tall
	if int(now.get("facing", 1)) < 0:
		for k: String in out:
			out[k] = (out[k] as Vector2) * Vector2(-1, 1)
	return out


## Both arms of a painted figure as a mesh that hangs on the same bones. CUSTOM0 of each point: how far along the forearm (0 elbow, 1 wrist), the way round it (cosine, sine), 0 near or 1 far arm.
static func mesh_of(fig: Object) -> ArrayMesh:
	var whole: ArrayMesh = fig.get("body")
	if not _cut.has(whole):
		_cut[whole] = _cuts_out(whole, fig.get("id"), Array(fig.get("at")))
	return _cut[whole]


static func _cuts_out(whole: ArrayMesh, number: Dictionary, at: Array) -> ArrayMesh:
	var was := whole.surface_get_arrays(0)
	var skin: PackedVector3Array = was[Mesh.ARRAY_VERTEX]
	var hangs_on: PackedInt32Array = was[Mesh.ARRAY_BONES]
	var with: PackedFloat32Array = was[Mesh.ARRAY_WEIGHTS]
	var many := hangs_on.size() / skin.size()                            # bones a point hangs on
	var arm_of := {}                                                     # number of a bone -> 0 near, 1 far
	for part in PARTS.split(" "):
		for side in 2:
			arm_of[number.get("%s_%s" % [part, "rl"[side]], -1)] = side
	arm_of.erase(-1)
	var kept := PackedInt32Array()                                       # numbers of the points that are arm
	var told := PackedFloat32Array()
	var off := PackedFloat32Array()                                      # how far each stands off the bone
	var usual: Array = [[], []]
	for i in skin.size():
		var held := 0.0
		var side := 0
		for k in range(i * many, (i + 1) * many):
			if with[k] > 0.0 and arm_of.has(hangs_on[k]):
				held += with[k]
				side = arm_of[hangs_on[k]]
		if held < 0.02:
			continue
		var elbow: Vector3 = at[number["lower_" + "rl"[side]]]
		var bone: Vector3 = at[number["hand_" + "rl"[side]]] - elbow
		var away := (skin[i] - elbow).slide(bone.normalized())
		var up := Vector3.UP.slide(bone.normalized())
		up = up.normalized() if up.length() > 1e-4 else Vector3.BACK
		var round_ := Vector2(away.dot(up), away.dot(bone.normalized().cross(up))).normalized()
		if round_ == Vector2.ZERO:
			round_ = Vector2.RIGHT
		var along := (skin[i] - elbow).dot(bone) / bone.length_squared()
		if along > CUFF_TO and along < 0.9:
			(usual[side] as Array).append(away.length())
		kept.append(i)
		off.append(away.length())
		told.append_array([along, round_.x, round_.y, float(side)])
	for side in 2:
		(usual[side] as Array).sort()
	var breadth := [INF, INF]
	for side in 2:
		if not (usual[side] as Array).is_empty():
			breadth[side] = usual[side][(usual[side] as Array).size() / 2]
	var opens := [-INF, -INF]                                            # how far along the sleeve ends, if it is a wide one
	for n in kept.size():
		var side := int(told[n * 4 + 3])
		if told[n * 4] < CUFF_TO and off[n] > float(breadth[side]) * CUFF:
			opens[side] = maxf(opens[side], told[n * 4])
	var new := {}                                                        # old number -> new one
	for n in kept.size():
		var side := int(told[n * 4 + 3])
		var deep: float = opens[side] - told[n * 4]
		if deep < 0.0 or off[n] < float(breadth[side]) * (CUFF if deep < MOUTH else SKIN):
			new[kept[n]] = n
	var tris := PackedInt32Array()
	var were: PackedInt32Array = was[Mesh.ARRAY_INDEX]
	for t in were.size() / 3:
		var three := were.slice(t * 3, t * 3 + 3)
		if new.has(three[0]) and new.has(three[1]) and new.has(three[2]):
			for q in three:
				tris.append(new[q])
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_INDEX] = tris
	out[Mesh.ARRAY_CUSTOM0] = told
	for what: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		var each := many if what in [Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS] else 1
		var all_: Variant = was[what]
		var some: Variant = all_.slice(0, 0)
		for i in kept:
			some.append_array(all_.slice(i * each, (i + 1) * each))
		out[what] = some
	var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if many == 8:
		flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	var arms := ArrayMesh.new()
	arms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, flags)
	return arms

class_name PicShape
extends RefCounted
## Bends the painted pieces of a pack into a stance: every piece is a small mesh that follows a line, so nothing on him is a stiff board.
##   var shape := PicShape.make(pack, 300.0)
##   var s := shape.stance(DrwMoves.move("run"), 4.5, last)       a stance of kit draw, with his own head, wrists and stretch; last: the one before
##   for layer in shape.lay(s): layer.mesh, layer.points, layer.colours        back to front, px from the feet, looking right
## PicDoll draws these live, PicBake paints them into a sheet. What it does against the look of a paper doll:
## - An arm or a leg is ONE line round its joints. Both pieces follow it past the joint, so elbow, knee and wrist close at every angle.
##   What their ends look like there: PicEnds.
## - The trunk bends along the spine, a skirt below the hip goes with the thighs. The neck bends between collar and head. Toes stay flat.
## - The light stays where it is while a piece turns: what now looks at the lamp gets lighter, what turned away gets darker.
## - The near arm lies over his neck, as in the sheet python shows; raised it goes behind his head with all it holds, so his face stays free.
## - The far side is darker and cooler; where a piece comes out from under another one it is darker.
## - In a very fast blow the arm grows a little longer; the free hand and the wrists come after.

## From back to front. The same list as STAND in tools/pictures/pic_pack.py, which paints raw/sheet.png: what is approved there is what one sees here.
const ORDER: Array[String] = ["upper_f", "lower_f", "hand_f", "coat_f", "thigh_f", "shin_f", "foot_f", "tail", "hair", "cape", "scarf", "thigh_n", "shin_n", "foot_n",
	"trunk", "coat", "belt", "sash", "shield", "plume", "head", "beard", "ears", "hat", "weapon", "upper_n", "lower_n", "hand_n"]
const BEHIND: String = "foot_f"                    # after this one comes what hangs behind him
const LIMBS: Array[String] = ["upper", "lower", "hand", "thigh", "shin", "foot"]
const RAISED: float = 0.35                          # of the upper arm: the elbow so far above the shoulder is a raised arm
const OVER: Array[String] = ["upper_n", "weapon", "lower_n", "hand_n"]          # lies before cloth of the game that hangs on him
const ROWS: Dictionary = {"upper": 9, "lower": 9, "thigh": 9, "shin": 9, "trunk": 10, "head": 6, "weapon": 9, "cloth": 16, "foot": 9, "hand": 6}
const FAR: float = 0.68                             # light of the far side
const COOL: Color = Color(0.72, 0.78, 1.0)         # a shadow is not only darker
const LAMP: Vector2 = Vector2(-0.45, -0.89)        # from where the light comes in the picture
const TURNS: float = 0.30                          # how much the light of a piece changes when it turns away from the lamp
const UNDER: Dictionary = {"thigh": 0.30, "upper": 0.12, "cloth": 0.25, "shin": 0.0}      # how dark a piece is where it comes out from under another
const SKIRT: float = 0.55                          # how far what hangs below the hip goes with the thighs
const LONGER: float = 0.12                         # of an arm, in the fastest blows
const WRIST: float = 30.0                          # degrees it bends at most


class Bent:
	var piece: PicPack.Piece
	var part: String                       # its place in the order: "upper_f"
	var kind: String                       # what it is on
	var side: String                       # "_n", "_f" or ""
	var u: PackedFloat32Array              # rows: px along the bone from its joint
	var v: PackedFloat32Array              # columns: px beside it
	var uv: PackedVector2Array
	var rim: PackedVector2Array            # the same for pic_light.gdshader: this is the rim, not the picture
	var indices: PackedInt32Array
	var long: float                        # of the bone in the picture, in px of the hero
	var axis: float                        # angle of the bone in the picture


class Layer:
	var mesh: Bent
	var points: PackedVector2Array
	var lights: PackedFloat32Array         # 1: as it was painted
	var colours: PackedColorArray          # the same for the screen

	## Where a spot of the picture is now: 0,0 to 1,1 of the picture.
	func place(uv: Vector2) -> Vector2:
		for i in range(0, mesh.indices.size(), 3):
			var a := mesh.indices[i]
			var b := mesh.indices[i + 1]
			var c := mesh.indices[i + 2]
			var area := (mesh.uv[b] - mesh.uv[a]).cross(mesh.uv[c] - mesh.uv[a])
			var kb := (uv - mesh.uv[a]).cross(mesh.uv[c] - mesh.uv[a]) / area
			var kc := (mesh.uv[b] - mesh.uv[a]).cross(uv - mesh.uv[a]) / area
			if minf(kb, minf(kc, 1.0 - kb - kc)) >= -0.001:
				return points[a] + (points[b] - points[a]) * kb + (points[c] - points[a]) * kc
		return points[0]

	func moved(by: Vector2) -> Layer:
		var out := Layer.new()
		out.mesh = mesh
		out.points = Transform2D(0.0, by) * points
		out.lights = lights
		out.colours = colours
		return out


var pack: PicPack
var body: DrwBody
var tall: float
var lamp: Vector2 = LAMP                   # where the light comes from now, looking right
var gaze: float = 0.0                      # degrees the head turns more, down is +: to look at somebody
var ground: PicFloor                       # keeps feet, knees, hands and weapon out of the floor
var meshes: Array[Bent] = []
var pictures: Dictionary = {}              # Piece -> Image: as it is shown, its ends gone over into the next piece
var fist: Bent = null                      # the near hand for the far side, when the pack has a far hand of its own (open) and it takes hold


static func make(from: PicPack, how_tall: float) -> PicShape:
	var shape := PicShape.new()
	shape.pack = from
	shape.tall = how_tall
	shape.body = from.body(how_tall)
	shape.ground = PicFloor.new(from, shape.body, how_tall)
	shape.pictures = PicEnds.pictures(from)
	for part in _order(from):
		var side := part.right(2) if part.right(2) in ["_n", "_f"] else ""
		if from.has(part.trim_suffix(side)):
			shape._add(from.piece(part.trim_suffix(side), side), part, side)
	if from.has("hand_f"):
		shape._add(from.pieces.hand, "hand_f", "_f")
		shape.fist = shape.meshes.pop_back()
	return shape


## ORDER for the pieces of this pack: what has a name of its own, or says "over" what it lies, is put in its place.
static func _order(from: PicPack) -> Array[String]:
	var out := ORDER.duplicate()
	if not from.has("coat_f"):
		out.erase("coat_f")
	for id: String in from.pieces:
		var p: PicPack.Piece = from.pieces[id]
		var over: String = p.more.get("over", "")
		if id.trim_suffix("_f") in PicPack.NEEDED or id == "weapon" or over == "" and (id in ORDER and p.on in ["cloth", "head", "trunk"]):
			continue
		out.erase(id)
		var side := ""
		if p.on in LIMBS:                      # a bracer, a shield on the arm
			side = "_" + str(p.more.get("side", "f" if id == "shield" else "n"))
		over = over if over != "" else (p.on if p.on != "cloth" else "behind")
		var at := out.find(over + side if side != "" or out.has(over) else over + "_n")
		out.insert((at if at >= 0 else out.find(BEHIND)) + 1, id + side)
	return out


func _add(p: PicPack.Piece, part: String, side: String) -> void:
	var m := Bent.new()
	m.piece = p
	m.part = part
	m.side = side
	m.kind = p.on
	var k := pack.scale_for(tall)
	var from := p.from
	var way := p.to - p.from
	match m.kind:
		"foot":
			from += Vector2(0, float(pack.bones.ankle))
			way = Vector2.RIGHT
		"head": way = Vector2.UP
		"hand": way = way if way != Vector2.ZERO else pack.palm(side)
		"trunk": way = way if way != Vector2.ZERO else Vector2(pack.bones.neck[0], pack.bones.neck[1])
	m.axis = way.angle()
	m.long = way.length() * k
	var along := way.normalized()
	var across := along.orthogonal() * -1.0
	var box := Rect2()
	var size := Vector2(p.image.get_size())
	for corner: Vector2 in [Vector2.ZERO, Vector2(size.x, 0), Vector2(0, size.y), size]:
		var c := Vector2((corner - from).dot(along), (corner - from).dot(across))
		box = Rect2(c, Vector2.ZERO) if corner == Vector2.ZERO else box.expand(c)
	var rows: int = ROWS.get(m.kind, 6)
	if m.kind in ["upper", "lower", "hand", "thigh", "shin"]:  # rows just at the joints, and two behind each
		var ends := [minf(box.position.x * k, -1.0), maxf(box.end.x * k, m.long + 1.0)]
		m.u.append_array([ends[0], ends[0] * 0.5])
		for i in rows - 4:
			m.u.append(m.long * i / (rows - 5))
		m.u.append_array([lerpf(m.long, ends[1], 0.5), ends[1]])
	elif m.kind == "head":                                     # the neck, then the head
		m.u.append_array([minf(box.position.x * k, -1.0), 0.0])
		for i in range(1, rows - 1):
			m.u.append(box.end.x * k * i / (rows - 2))
	else:
		for i in rows:
			m.u.append((box.position.x + box.size.x * i / (rows - 1)) * k)
		if m.kind == "weapon":                                 # a row where the head begins
			m.u[m.u.bsearch(minf(ground.shaft, m.u[-2]))] = minf(ground.shaft, m.u[-2])
	for x: float in [box.position.y, clampf(0.0, box.position.y + 1.0, box.end.y - 1.0), box.end.y]:
		m.v.append(x * k)
	for u in m.u:
		for v in m.v:
			m.uv.append((from + along * u / k + across * v / k) / size)
	m.rim = Transform2D(0.0, Vector2(2, 0)) * m.uv
	for i in rows - 1:
		for c in 2:
			var a := i * 3 + c
			m.indices.append_array([a, a + 1, a + 3, a + 1, a + 4, a + 3])
	meshes.append(m)


# --- the stance -------------------------------------------------------------------------------------------------------------------

## The stance of a step of a move, which may lie between two. `last`: the stance one step before, or {}: from it come the drag of the hands and
## the stretch. `from`: a pose he comes from and how much of it is left, [pose, 0..1].
func stance(move: DrwMove, step: float, last: Dictionary = {}, from: Array = []) -> Dictionary:
	var pose := move.pose(step)
	if not from.is_empty() and from[1] > 0.0:
		pose = blend(pose, from[0], from[1])
	var s := body.stance(pose)
	s.pose = pose
	s.floor = not s.air or move.pose(0.0).get("air", 0.0) < 0.5            # he may leap within a blow that began on the ground
	var turned: float = pose.get("blade", 0.0) - (last.blade if last.has("blade") else pose.get("blade", 0.0))
	var hits := is_equal_approx(step, move.contact)
	if not hits and absf(turned) > DrwTake.FAST:
		s.bow = clampf(turned * DrwTake.BOW, -62.0, 62.0)
		if body.tip(s).y > tall * -0.03 and not s.air:
			s.bow = 0.0
		s.tip = body.tip(s)
	return settle(s, last, hits)


## What a painted hero needs more than a drawn one: his own neck, wrists that lead the weapon and drag behind, an arm that stretches.
func settle(s: Dictionary, last: Dictionary = {}, hits: bool = false) -> Dictionary:
	var middle: Vector2 = pack.bones.middle
	s.head = s.neck + (s.head - s.neck).rotated(atan2(middle.x, -middle.y) - deg_to_rad(16.0))
	s.head_deg += gaze
	if last.has("shoulder") and not hits:
		var shoulder: Vector2 = s.lines.upper_n[0]
		var way: Vector2 = s.hand_n - shoulder
		var went: float = (way - last.shoulder).length() / (body.bones.upper + body.bones.lower)
		s.hand_n += way * LONGER * smoothstep(0.35, 1.0, went)
		s = body.joints(s)
	ground.stand(s)
	s.shoulder = s.hand_n - s.lines.upper_n[0]
	for side: String in ["_n", "_f"]:
		var arm: float = s["hand" + side + "_deg"]
		var bend := 0.0
		if pack.has("weapon") and (side == "_n" or ground.holds(s)):
			bend = wrapf(s.blade - arm, -180.0, 180.0) * 0.3
		elif last.has("arm" + side):
			bend = -wrapf(arm - last["arm" + side], -180.0, 180.0) * 1.2
		bend = clampf(bend, -WRIST, WRIST)
		s["wrist" + side] = lerpf(last.get("wrist" + side, bend), bend, 1.0 if hits else 0.45)
		s["arm" + side] = arm
	return s


## Two poses in one: `much` of `b` in `a`. Hands go round the shoulder, blades the short way.
static func blend(a: Dictionary, b: Dictionary, much: float) -> Dictionary:
	var out := a.duplicate()
	for id: String in a:
		if not b.has(id) or id in ["bend_n", "bend_f", "air", "spin", "wind"]:
			continue
		if id == "blade":
			out[id] = a[id] + wrapf(b[id] - a[id], -180.0, 180.0) * much
		elif id in ["hand_n", "hand_f"]:
			out[id] = Vector2.from_angle(lerp_angle(a[id].angle(), b[id].angle(), much)) * lerpf(a[id].length(), b[id].length(), much)
		else:
			out[id] = lerp(a[id], b[id], much)
		if id in ["foot_n", "foot_f"]:             # lifted on its way, not dragged over the floor
			out[id].y -= absf(a[id].x - b[id].x) * much * (1.0 - much) * 1.2
	return out


# --- the pictures -----------------------------------------------------------------------------------------------------------------

func lay(s: Dictionary) -> Array[Layer]:
	var out: Array[Layer] = []
	var lines := {}
	for side: String in ["_n", "_f"]:
		var fist: Vector2 = s["hand" + side]
		var h := deg_to_rad(s["hand" + side + "_deg"] + s.get("wrist" + side, 0.0))
		var palm := float(pack.bones.palm) * tall / pack.height
		lines["arm" + side] = PackedVector2Array([s.lines["upper" + side][0], s.lines["upper" + side][1], fist - Vector2.from_angle(h) * palm, fist])
		lines["leg" + side] = PackedVector2Array([s.lines["thigh" + side][0], s.lines["thigh" + side][1], s["foot" + side]])
	for m in meshes:
		if m.kind == "cloth" and not s.cloth.has(m.piece.name):
			continue
		out.append(bend(fist if m.part == "hand_f" and fist != null and ground.holds(s) else m, s, lines))
	var arm: PackedVector2Array = s.lines.upper_n
	if arm[0].y - arm[1].y > RAISED * arm[0].distance_to(arm[1]):
		var head := head_of(out)
		for i in range(head + 1, out.size()):
			if out[i].mesh.part in OVER:
				out.insert(head, out.pop_at(i))
				head += 1
	return out


## The place of his head among the layers.
static func head_of(layers: Array[Layer]) -> int:
	return layers.find_custom(func(l: Layer) -> bool: return l.mesh.part == "head")


## One piece in a stance.
func bend(m: Bent, s: Dictionary, lines: Dictionary = {}) -> Layer:
	var middle := PackedVector2Array()
	var angle := PackedFloat32Array()
	var wide := 1.0
	match m.kind:
		"upper": _limb(middle, angle, m, lines["arm" + m.side], 0)
		"lower": _limb(middle, angle, m, lines["arm" + m.side], 1)
		"hand": _limb(middle, angle, m, lines["arm" + m.side], 2)
		"thigh": _limb(middle, angle, m, lines["leg" + m.side], 0)
		"shin": _limb(middle, angle, m, lines["leg" + m.side], 1)
		"foot": _foot(middle, angle, m, s["foot" + m.side], deg_to_rad(s["foot" + m.side + "_deg"]), s.air)
		"trunk":
			_trunk(middle, angle, m, s)
			wide = (1.0 - 0.08 * absf(s.twist) / maxf(-float(body.bones.neck[1]) * 0.12, 0.01)) / sqrt(s.stretch)
		"head": _head(middle, angle, m, s)
		"weapon":
			for u in m.u:
				var at := ground.on_weapon(s, u)
				middle.append(at[0])
				angle.append(at[1])
		"cloth": _cloth(middle, angle, m, s.cloth[m.piece.name])
	var out := Layer.new()
	out.mesh = m
	var side := FAR if m.side == "_f" and not m.piece.name.ends_with("_f") or m.part == "coat_f" else 1.0
	var painted := LAMP.dot(Vector2.from_angle(m.axis + PI * 0.5))
	var under: float = UNDER.get(m.kind, 0.0)
	var lies: bool = m.kind in ["trunk", "cloth"] and s.floor          # a skirt and a coat lie down on the floor
	for i in m.u.size():
		var u := m.u[i]
		var beside := Vector2.from_angle(angle[i] + PI * 0.5)
		var turned := (lamp.dot(beside) - painted) * TURNS
		var hidden := under * clampf(1.0 - u / maxf(m.long * 0.45, 1.0), 0.0, 1.0)
		var high := 1.04 + 0.14 * clampf(-middle[i].y / tall - 0.5, -0.5, 0.5) - hidden
		for c in 3:
			var lit := (high + turned * (c - 1)) * side
			var at := middle[i] + beside * m.v[c] * wide
			out.points.append(Vector2(at.x, minf(at.y, 0.0)) if lies else at)
			out.lights.append(lit)
			out.colours.append(tone(lit))
	return out


## The colour a picture is multiplied with in so much light.
static func tone(lit: float) -> Color:
	return Color(lit, lit, lit) if lit >= 1.0 else Color(Color.WHITE.lerp(COOL, minf((1.0 - lit) * 1.6, 1.0)) * lit, 1.0)


## A piece on a stretch of a line round corners: past its joint it goes on along the next one, so two pieces share the bend.
func _limb(middle: PackedVector2Array, angle: PackedFloat32Array, m: Bent, line: PackedVector2Array, part: int) -> void:
	var start := 0.0
	for i in part:
		start += line[i].distance_to(line[i + 1])
	var here := line[part].distance_to(line[part + 1])
	var half := (m.v[2] - m.v[0]) * 0.5
	var round_ := minf(half, 0.42 * minf(line[0].distance_to(line[1]), line[1].distance_to(line[2])))
	var way := line[part + 1] - line[part]
	for u in m.u:
		var d := u if u <= 0.0 else (here + u - m.long if u >= m.long else u * here / maxf(m.long, 0.001))
		along(line, start + d, round_, middle, angle)
		# Folded tight, as a knee under a jumping body, a joint is no arc: both pieces stay straight and turn on their round ends.
		var other := part + 1 if d > here * 0.5 else part - 1
		if other >= 0 and other < line.size() - 1:
			var tight := smoothstep(1.0, 1.9, absf(way.angle_to(line[other + 1] - line[other])))
			middle[-1] = middle[-1].lerp(line[part] + way / maxf(here, 0.001) * d, tight)
			angle[-1] = lerp_angle(angle[-1], way.angle(), tight)


## The place `d` px along a line whose corners are round, and the way it goes there. Before and after the line it goes straight on.
static func along(line: PackedVector2Array, d: float, round_: float, middle: PackedVector2Array, angle: PackedFloat32Array) -> void:
	var last := line.size() - 2
	var start := 0.0
	for i in last + 1:
		var way := line[i + 1] - line[i]
		var long := way.length()
		if d > start + long and i < last:
			if d < start + long + round_:                              # just behind the corner
				_corner(line, i, (d - start - long) / round_ * 0.5 + 0.5, round_, middle, angle)
				return
			start += long
			continue
		if i < last and d > start + long - round_:                     # just before it
			_corner(line, i, (d - start - long) / round_ * 0.5 + 0.5, round_, middle, angle)
			return
		middle.append(line[i] + way / maxf(long, 0.001) * (d - start))
		angle.append(way.angle())
		return


static func _corner(line: PackedVector2Array, i: int, t: float, round_: float, middle: PackedVector2Array, angle: PackedFloat32Array) -> void:
	var corner := line[i + 1]
	var in_ := (corner - line[i]).normalized()
	var out := (line[i + 2] - corner).normalized()
	var a := corner - in_ * round_
	var b := corner + out * round_
	var top := corner + (corner - (a + b) * 0.5) * 0.5              # a knee is no hose
	middle.append(a * (1.0 - t) * (1.0 - t) + top * 2.0 * t * (1.0 - t) + b * t * t)
	angle.append(lerp_angle(in_.angle(), out.angle(), smoothstep(0.0, 1.0, t)))


## On the floor the toes stay flat while the heel comes up; in the air they hang back a little.
func _foot(middle: PackedVector2Array, angle: PackedFloat32Array, m: Bent, ankle: Vector2, deg: float, air: bool) -> void:
	var ball: float = body.bones.ball
	var sole := ankle + Vector2(0, body.bones.ankle).rotated(deg)
	var at := sole + Vector2(ball, 0).rotated(deg)
	var toes := deg if deg <= 0.0 else deg * 0.72
	if deg > 0.0 and not air:                      # their tips lie on the floor
		toes = minf(toes, asin(clampf(-at.y / maxf(float(pack.bones.toe) * tall / pack.height - ball, 1.0), 0.0, 1.0)))
	for u in m.u:
		var t := smoothstep(ball * 0.7, ball * 1.3, u)
		middle.append(sole + Vector2(u, 0).rotated(deg) if u <= ball else at + Vector2(u - ball, 0).rotated(toes))
		angle.append(lerpf(deg, toes, t))


func _trunk(middle: PackedVector2Array, angle: PackedFloat32Array, m: Bent, s: Dictionary) -> void:
	var up := Vector2.from_angle(m.axis)
	var off := PicPack._v(m.piece.more.get("at", [0, 0])) * pack.scale_for(tall)
	var thighs := 0.0
	for side: String in ["_n", "_f"]:
		var way: Vector2 = s.lines["thigh" + side][1] - s.lines["thigh" + side][0]
		thighs += rad_to_deg(way.angle_to(Vector2.DOWN)) * -0.5
	for u in m.u:
		var p := up * u + off
		if p.y > 0.0:                                                  # below the hip
			var with := smoothstep(0.0, tall * 0.14, p.y) * SKIRT
			var turn := deg_to_rad(lerpf(s.lean, clampf(thighs, s.lean - 60.0, s.lean + 60.0), with))
			middle.append(s.pelvis + p.rotated(lerpf(deg_to_rad(s.lean), turn, 0.6)))
			angle.append(m.axis + turn)
		else:
			middle.append(body.on_trunk(s, p))
			angle.append(m.axis + deg_to_rad(s.lean + s.curl * minf(p.y / float(body.bones.neck[1]), 1.0)))


## The head is one piece from the chin up; the neck below it bends to where the collar is.
func _head(middle: PackedVector2Array, angle: PackedFloat32Array, m: Bent, s: Dictionary) -> void:
	var k := pack.scale_for(tall)
	var turn := deg_to_rad(s.head_deg)
	var off := PicPack._v(m.piece.more.get("at", [0, 0])) * k
	var from: Vector2 = off - (pack.bones.middle as Vector2) * k
	var torn: Vector2 = s.neck - (s.head + from.rotated(turn))
	var lean := deg_to_rad((s.lean + s.curl) * 0.6)
	var chin: float = (pack.bones.middle as Vector2).length() * k * 0.75
	for u in m.u:
		var loose := 1.0 - smoothstep(0.0, chin, u) if m.part == "head" else 0.0          # hat and ears sit on it, the neck is his own
		middle.append(s.head + (from + Vector2(0, -u)).rotated(turn) + torn * loose)
		angle.append(m.axis + lerpf(turn, lean, loose * 0.7))


func _cloth(middle: PackedVector2Array, angle: PackedFloat32Array, m: Bent, chain: PackedVector2Array) -> void:
	var n := chain.size() - 1
	for u in m.u:
		var at := clampf(u / m.long, 0.0, 1.0) * n
		var i := mini(int(at), n - 1)
		var t := at - i
		var b := chain[i]
		var c := chain[i + 1]
		var a := chain[i - 1] if i > 0 else b * 2.0 - c
		var d := chain[i + 2] if i + 2 <= n else c * 2.0 - b
		var way := 0.5 * ((c - a) + (2.0 * a - 5.0 * b + 4.0 * c - d) * 2.0 * t + (3.0 * b - a - 3.0 * c + d) * 3.0 * t * t)
		var here := 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t)
		var past := u - clampf(u, 0.0, m.long)
		middle.append(here + way.normalized() * past)
		angle.append(way.angle())


## Named places of a stance, as DrwBody.points gives them, and the ends of his cloth as "loose_...".
func points(s: Dictionary) -> Dictionary:
	var out := body.points(s)
	for id: String in s.cloth:
		out["loose_" + id] = s.cloth[id][-1]
	return out

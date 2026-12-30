class_name PicFloor
extends RefCounted
## Nothing of him sinks into the floor: knees, hands and weapon of a stance are set on it by their lowest px, not by their middle line. His feet
## stand on it already, by kit draw, and PicShape keeps his toes out of it.
##   var ground := PicFloor.new(pack, body, tall)      measures his pictures once; PicShape does it
##   ground.stand(s)                                  changes a stance of PicShape so that it stands on the floor; one in the air stays as it is
## - Who kneels does so on his knee, not on the bone in it.
## - A weapon turns up a little, then the hand goes up a little, then it points past the eye and looks shorter. Only then the hand goes up more.
## - A broad head (hammer, axe, anchor) is never squeezed: only its shaft gets shorter.

const TURN: float = 16.0               # degrees a weapon turns at most to stay above the floor
const LIFT: float = 0.08               # body heights the hand goes up before the weapon gets shorter
const LEAST: float = 0.4               # of its length: what is left of a blade or a shaft
const BROAD: float = 1.9               # so many times broader than the shaft is a head
const SLIM: float = 2.2                # longer than so many times its breadth it is a blade, and may look shorter as a whole
const SLICES: int = 24
const POLE: float = 0.4                # of the bending of a blade in a fast swing

var body: DrwBody
var tall: float
var shaft: float = 0.0                 # px from the fist to where a broad head begins; no such head: to the tip
var knee: float = 0.0                  # px the thigh goes on over the middle of the knee
var fingers: float = 0.0               # px from the middle of the fist to the finger tips
var _corners := PackedVector2Array()   # of the weapon: px along it from the fist, px beside it
var _shin := PackedVector2Array()      # and of the shin, from the knee


func _init(pack: PicPack, of: DrwBody, how_tall: float) -> void:
	body = of
	tall = how_tall
	var k := pack.scale_for(tall)
	for q in _corners_of(pack.pieces.thigh, k):
		knee = maxf(knee, (q - Vector2(body.bones.thigh, 0)).length() if q.x > body.bones.thigh else 0.0)
	_shin = Array(_corners_of(pack.pieces.shin, k, true)).filter(func(q: Vector2) -> bool: return q.x < body.bones.shin * 0.8)      # the foot has the rest
	_shin = Geometry2D.convex_hull(_shin)
	var hand := PicPack.solid(pack.pieces.hand.image).size
	fingers = maxf((maxf(hand.x, hand.y) - float(pack.bones.palm)) * k, 0.0) * 0.8
	shaft = body.bones.reach
	if pack.has("weapon"):
		_measure(pack.pieces.weapon, k)


## The corners of a piece: px of the hero along its bone from its joint, px beside it. `all`: both edges all along it, not only the outmost.
static func _corners_of(p: PicPack.Piece, k: float, all: bool = false) -> PackedVector2Array:
	var along := (p.to - p.from).normalized()
	var lies := absf(along.x) > absf(along.y)          # its bone goes across the picture: look column by column
	var size := p.image.get_size()
	var out := PackedVector2Array()
	for i in size.x if lies else size.y:
		var slice := PicPack.solid(p.image.get_region(Rect2i(i, 0, 1, size.y) if lies else Rect2i(0, i, size.x, 1)))
		for edge: int in ([slice.position.y, slice.end.y] if lies else [slice.position.x, slice.end.x]) if slice.has_area() else []:
			for q: Vector2 in [Vector2(i, edge), Vector2(i + 1, edge)] if lies else [Vector2(edge, i), Vector2(edge, i + 1)]:
				out.append(Vector2((q - p.from).dot(along), along.cross(q - p.from)) * k)
	return out if all else Geometry2D.convex_hull(out)


## Where the head of the weapon begins, if it has one.
func _measure(p: PicPack.Piece, k: float) -> void:
	var points := _corners_of(p, k, true)
	_corners = Geometry2D.convex_hull(points)
	var broad := PackedVector2Array()                  # of each slice between fist and tip: from, to
	broad.resize(SLICES)
	broad.fill(Vector2(INF, -INF))
	var long: float = body.bones.reach
	for q in points:
		var i := int(q.x / long * SLICES)
		if q.x > 0.0 and i < SLICES:
			broad[i] = Vector2(minf(broad[i].x, q.y), maxf(broad[i].y, q.y))
	var wide := Array(broad).map(func(b: Vector2) -> float: return maxf(b.y - b.x, 0.0))
	var thin := wide.slice(2, SLICES / 2 - 1)
	thin.sort()
	var usual: float = thin[thin.size() / 2]
	var most: float = wide.slice(SLICES / 2).max()
	if most > usual * BROAD:
		var first := wide.find_custom(func(w: float) -> bool: return w > (most + usual) * 0.5, 2)
		var from := long * first / SLICES
		shaft = from if long - from < most * SLIM else shaft


## A place `u` px along the weapon in a stance, and the way it goes there. Pointing past the eye it looks shorter; in a fast swing it hangs
## back, the pole of a hammer less than a blade. A broad head stays as it is.
func on_weapon(s: Dictionary, u: float) -> Array:
	var long: float = body.bones.reach
	var end: float = (s.reach * long - long + shaft) * minf(u, shaft) / shaft if u > 0.0 else u
	var hang := float(s.get("bow", 0.0)) * maxf(end, 0.0) / maxf(long, 1.0) * (1.0 if shaft == long else POLE)
	var way := deg_to_rad(s.blade - hang * 2.0)
	var past := maxf(u - shaft, 0.0) * (1.0 if shaft < long else float(s.reach))
	return [s.hand_n + Vector2.from_angle(deg_to_rad(s.blade - hang)) * end + Vector2.from_angle(way) * past, way]


## The lowest px of the weapon in a stance: more than 0 is in the floor.
func lowest(s: Dictionary) -> float:
	var low := -INF
	for c in _corners:
		var at := on_weapon(s, c.x)
		low = maxf(low, at[0].y + cos(at[1]) * c.y)
	return low


## Has the far hand taken hold of the weapon too? In a run the two hands only pass each other.
func holds(s: Dictionary) -> bool:
	return not _corners.is_empty() and s.get("pose", {}).get("grip", 0.0) > 0.5 and s.hand_f.distance_to(s.hand_n) < absf(body.bones.grip) * 1.6


## Sets a stance on the floor.
func stand(s: Dictionary) -> void:
	if not s.floor:
		return
	for i in 3:
		var low := maxf(_kneels(s.lines.shin_n), _kneels(s.lines.shin_f))
		if low <= 0.0:
			break
		for id: String in ["pelvis", "head", "hand_n", "hand_f"]:
			s[id].y -= low * 1.3
		s.merge(body.joints(s), true)
	if maxf(s.hand_n.y, s.hand_f.y) > -fingers:
		s.hand_n.y = minf(s.hand_n.y, -fingers)
		s.hand_f.y = minf(s.hand_f.y, -fingers)
		s.merge(body.joints(s), true)
	if not _corners.is_empty():
		_weapon(s)


## The lowest px of a leg from the knee down to the ankle.
func _kneels(shin: Array) -> float:
	var low: float = shin[0].y + knee
	var way: Vector2 = (shin[1] - shin[0]).normalized()
	for q in _shin:
		low = maxf(low, shin[0].y + way.y * q.x + way.x * q.y)
	return low


func _weapon(s: Dictionary) -> void:
	s.reach = s.get("pose", {}).get("reach", 1.0)
	if lowest(s) > 0.0:
		s.bow = 0.0
		var long: float = body.bones.reach
		var most: float = LIFT * tall
		if not _until(s, "blade", s.blade - TURN * cos(deg_to_rad(s.blade))):
			_lift(s, minf(lowest(s), most))
			if lowest(s) > 0.0 and not _until(s, "reach", minf((LEAST * shaft + long - shaft) / long, s.reach)):
				_lift(s, lowest(s))
	s.tip = body.tip(s)


## Changes one number of the stance towards another until the weapon is out of the floor. false: that was not enough.
func _until(s: Dictionary, word: String, end: float) -> bool:
	var from: float = s[word]
	s[word] = end
	if lowest(s) > 0.0:
		return false
	for i in 6:
		s[word] = (from + end) * 0.5
		if lowest(s) > 0.0:
			from = s[word]
		else:
			end = s[word]
	s[word] = end
	return true


func _lift(s: Dictionary, px: float) -> void:
	if holds(s):
		s.hand_f.y -= px
	s.hand_n.y -= px
	s.merge(body.joints(s), true)

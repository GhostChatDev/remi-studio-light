class_name MtrRules
extends RefCounted
## What must stay true of a hand that turns into matter, as plain sums: no node, no screen. MtrHand and MtrBreak ask here, and the tests too.
## Points are px of the picture, y down; lengths are body heights, times are steps of 1/60 second.
##   {"elbow", "wrist", "fist": Vector2}          needed. More: "shoulder"; "reach": one body height along the forearm as it is seen (shorter when it points at us);
##   "face": Vector2, the middle of the face; "behind": the arm is behind the body; "toward": 0 to 1, how much it points at us; "floor": y of the ground he stands on

const LONG: float = 0.50                   # body heights from the middle of the fist to the point of a blade that has grown
const ROOT: float = 22.0                   # where on the picture of a blade (512 units) the wrist lies,
const FIST: float = 72.0                   # the middle of the fist,
const POINT: float = 506.0                 # and its point
const TALL_UNITS: float = 176.0            # units a picture of a blade is high
const UNITS: float = 512.0
const MELTS: float = 56.0                  # units over which its root goes over into the arm
const GROWS: Vector2 = Vector2(0.50, 1.0)  # of the share of the arm: from where on the blade grows, and when it is whole
const FROM: float = 1.95                   # how far along the arm the border begins (0 elbow, 1 wrist, about 1.6 finger tips): beyond the fingers,
const TO: float = -0.12                    # and where it ends: a little above the elbow
const JAG: float = 0.55                    # parts of a forearm by which the border runs ahead and stays behind
const FACE: float = 0.078                  # radius of the place round the middle of the face, in body heights, into which no blade comes
const FACE_SOFT: float = 0.035             # and over which it comes back
const SHORTEST: float = 0.16               # body heights: a blade that is seen shorter than this points at us and is not drawn
const LUMP: Vector2 = Vector2(0.55, 0.85)  # of "toward": from where on a lump closes the fist, and when it is whole
const LUMP_LARGE: float = 0.130            # body heights
const ABOVE_FLOOR: float = 0.012           # body heights the point keeps off the ground
const LAG_TAKES: float = 0.60              # when the arm turns by 1, a soft point is left behind by so much
const LAG_SPRING: float = 0.16             # a step: how hard it swings back
const LAG_KEEPS: float = 0.45              # a step: how much of its swing it keeps
const LAG_MOST: float = 0.32               # radians
const WHIPS: float = 1.8                   # radians the arm turns in one step when he looks the other way all at once: that is no swing

## A blow with a hand of matter. ONE row: no matter is stronger, heavier or longer than another.
const BLOW: Dictionary = {"times": 2.0, "stop": 12, "weight": 3}        # harm of a plain blow times this; steps both stand still; 1 to 4 as in ActWeight
const CRACKS: Vector2 = Vector2(3.0, 9.0)  # steps after the touch in which the crack opens
const HOLDS: int = 10                      # steps it stays on him at least, also in a game without a hit stop
const LASTS: int = 54                      # steps after it broke until nothing of it is left
const CALM: float = 0.5                    # of the pieces, for players who want less motion


## How far the blade has grown when so much of the arm has turned.
static func grown(share: float) -> float:
	return smoothstep(GROWS.x, GROWS.y, share)


## Where the border stands on the arm. u: 0 elbow, 1 wrist. All of it beyond this is matter.
static func border(share: float) -> float:
	return lerpf(FROM, TO, clampf(share, 0.0, 1.0))


## Is this place of the arm matter? high: 0 to 1, how high the painted skin stands there, so the border is never a straight cut.
static func turned(u: float, high: float, share: float) -> bool:
	return share > 0.0 and u + (high - 0.5) * JAG > border(share)


## The blade: it begins at the wrist and goes on along the forearm, straight. lag: radians its point stays behind (only soft matters, never in the hit).
## -> {root, way, long (px from the wrist to the point), line: joints from the wrist to the point, behind,
## cut: 1, or what the ground has left of it, seen: false when it points at us or there is no room for it}
static func blade(p: Dictionary, tall: float, grown_: float, lag: float = 0.0, long: float = LONG) -> Dictionary:
	var fore: Vector2 = p.wrist - p.elbow
	var reach: Vector2 = p.get("reach", fore.normalized() * tall)
	var way := reach.normalized() if reach.length() > 0.01 * tall else Vector2.RIGHT
	var unit := long * reach.length() / (POINT - FIST)                 # px of one unit, along
	var whole := unit * (POINT - ROOT) * grown_
	var far := whole
	if p.has("floor") and way.y > 0.01:                                # it never goes into the ground: it is as much shorter
		far = clampf((float(p.floor) - ABOVE_FLOOR * tall - p.wrist.y) / way.y, 0.0, whole)
	var fist_at := clampf((p.fist - p.wrist).dot(way), 0.0, far)
	var line := PackedVector2Array()
	for i in 9:
		var d := far * i / 8.0
		var q: Vector2 = way * d
		if lag != 0.0 and d > fist_at:
			var on := (d - fist_at) / maxf(far - fist_at, 0.001)
			q = way * fist_at + (way * (d - fist_at)).rotated(lag * on * on)
		line.append(p.wrist + q)
	return {"root": p.wrist, "way": way, "long": far, "line": line, "behind": bool(p.get("behind", false)), "cut": far / maxf(whole, 0.001), "seen": far > SHORTEST * tall * minf(grown_ * 2.0, 1.0) and grown_ > 0.02}


## How much of the lump is there that closes a fist which points at us.
static func lump(p: Dictionary) -> float:
	return 0.0 if p.get("behind", false) else smoothstep(LUMP.x, LUMP.y, float(p.get("toward", 0.0)))


## How much of the blade is seen at a place: nothing of it over the face. The shader does the same sum.
static func clear(at: Vector2, p: Dictionary, tall: float) -> float:
	if not p.has("face") or p.get("behind", false):
		return 1.0
	return smoothstep(FACE * tall, (FACE + FACE_SOFT) * tall, at.distance_to(p.face))


## The point of a soft matter hangs on a spring. hangs.x: radians it is off the line of the arm, hangs.y: radians a step it moves back. arm: radians the arm turned in this step.
## -> the same a step later. stiff: in the hit it does not hang at all.
static func lags(hangs: Vector2, arm: float, stiff: bool) -> Vector2:
	if stiff or absf(arm) > WHIPS:
		return Vector2.ZERO
	var off := hangs.x - LAG_TAKES * arm
	var back := LAG_KEEPS * hangs.y - LAG_SPRING * off
	return Vector2(clampf(off + back, -LAG_MOST, LAG_MOST), back)


## The elbow between shoulder and hand, for two bones of this length: it points down and back when he looks to the right.
static func elbow(shoulder: Vector2, hand: Vector2, upper: float, fore: float) -> Vector2:
	var far := clampf(shoulder.distance_to(hand), absf(upper - fore) + 0.01, upper + fore - 0.01)
	var bend := acos(clampf((upper * upper + far * far - fore * fore) / (2.0 * upper * far), -1.0, 1.0))
	return shoulder + (shoulder.direction_to(hand) if hand != shoulder else Vector2.DOWN).rotated(bend) * upper


## The harm of a blow that breaks. others: what else would multiply it (he is frozen already, a lucky hit ...): the largest one counts, never their product.
static func harm(plain: int, others: Array = []) -> int:
	var most := float(BLOW.times)
	for o: float in others:
		most = maxf(most, o)
	return roundi(plain * most)


## Of a number of pieces, those who want less motion see half, and always one.
static func many(all_: int, calm: bool) -> int:
	return all_ if not calm or all_ <= 1 else ceili(all_ * CALM)

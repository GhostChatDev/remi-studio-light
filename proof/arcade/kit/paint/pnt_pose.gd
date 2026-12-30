class_name PntPose
extends RefCounted
## A pose of a painted figure as a row of numbers, and the text in which poses are written.
##   var p := PntPose.rest();  p[PntPose.LEAN] = 12.0
##   var book := PntPose.read(FileAccess.get_file_as_string("res://kit/paint/poses/kesra.txt"), told)      {"reed_1.wind": numbers, ...}
## Lengths in body heights: x ahead, y up, z towards the one who looks at the picture. Turns in degrees. What each word means: WORDS.

## word -> [how many numbers, usual, meaning]
const WORDS: Dictionary = {
	"hips": [3, [0.0, 0.50, 0.0], "place of the hips: ahead, up, near"],
	"yaw": [1, [42.0], "where the hips look: 0 ahead, 90 at us, 180 back"],
	"lean": [1, [0.0], "the whole trunk falls ahead"],
	"bow": [1, [0.0], "the hips bow in their own way"],
	"side": [1, [0.0], "the hips tip to their left"],
	"twist": [1, [0.0], "the chest turns further towards us than the hips"],
	"bend": [1, [6.0], "the chest falls ahead, on top of lean"],
	"crunch": [1, [0.0], "the chest bows in its own way"],
	"tip": [1, [0.0], "the chest tips to its left"],
	"look": [1, [26.0], "where the face looks: 0 ahead, 90 at us"],
	"nod": [1, [0.0], "the face looks down"],
	"tilt": [1, [0.0], "the head tips to its left"],
	"hand_r": [3, [0.10, -0.20, 0.16], "the hand near us, from the middle of the chest"],
	"hand_l": [3, [0.16, -0.18, -0.06], "the far hand"],
	"both": [1, [1.0], "1: the far hand holds the shaft too"],
	"slide": [1, [0.0], "how far up the shaft the near hand holds it"],
	"grip": [1, [-0.17], "where on the shaft the far hand holds it, from the near one"],
	"elbow_r": [3, [-0.4, -0.8, 0.5], "the way the near elbow points"],
	"elbow_l": [3, [-0.2, -0.9, -0.5], "the way the far elbow points"],
	"aim": [1, [60.0], "the weapon in the picture: 0 ahead, 90 up, 180 back"],
	"deep": [1, [0.0], "and towards us"],
	"flat": [1, [0.0], "it turns round its own shaft"],
	"fist_r": [1, [1.0], "the near hand closed, 0 to 1"],
	"fist_l": [1, [1.0], "the far hand closed"],
	"foot_r": [5, [-0.10, 0.0, 0.07, 0.0, 50.0], "the near ball of the foot: ahead, up, near, heel up (degrees), where the toes look"],
	"foot_l": [5, [0.13, 0.0, -0.06, 0.0, 12.0], "the far foot"],
	"tumble": [1, [0.0], "the whole body turned over ahead"],
	"round": [1, [0.0], "everything turned round, like a top"],
	"long": [1, [0.0], "how much longer arm and weapon are drawn, 0 to 0.5"],
	"open": [1, [0.0], "wings, jaw or whatever this figure has"],
	"rest": [1, [0.0], "1: the lowest part of the body lies on the floor, whatever the hips say"],
	"drop": [1, [0.0], "1: the weapon has left the hand and lies on the floor before him"],
	"press": [2, [0.0, 90.0], "the far palm lies flat on something, 0 to 1, and where that looks: 90 up, 180 back at him (a wall)"],
}
const LINE_WORDS: Array[String] = ["like", "face", "steps", "hold", "with"]

static var at: Dictionary = {}              # word -> first place in the row
static var size: int = _count()
static var HIPS: int = at.hips
static var YAW: int = at.yaw
static var LEAN: int = at.lean
static var BOW: int = at.bow
static var SIDE: int = at.side
static var TWIST: int = at.twist
static var BEND: int = at.bend
static var CRUNCH: int = at.crunch
static var TIP: int = at.tip
static var LOOK: int = at.look
static var NOD: int = at.nod
static var TILT: int = at.tilt
static var HAND_R: int = at.hand_r
static var HAND_L: int = at.hand_l
static var BOTH: int = at.both
static var SLIDE: int = at.slide
static var GRIP: int = at.grip
static var ELBOW_R: int = at.elbow_r
static var ELBOW_L: int = at.elbow_l
static var AIM: int = at.aim
static var DEEP: int = at.deep
static var FLAT: int = at.flat
static var FIST_R: int = at.fist_r
static var FIST_L: int = at.fist_l
static var FOOT_R: int = at.foot_r
static var FOOT_L: int = at.foot_l
static var TUMBLE: int = at.tumble
static var ROUND: int = at.round
static var LONG: int = at.long
static var OPEN: int = at.open
static var REST: int = at.rest
static var DROP: int = at.drop
static var PRESS: int = at.press


static func _count() -> int:
	var n := 0
	for word: String in WORDS:
		at[word] = n
		n += WORDS[word][0]
	return n


static func rest() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for word: String in WORDS:
		out.append_array(PackedFloat32Array(WORDS[word][1]))
	return out


static func mix(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array:
	var out := a.duplicate()
	for i in size:
		out[i] = lerpf(a[i], b[i], k)
	return out


## Three poses, and the way through all of them without a corner: p1 at 0, p2 at 1.
static func glide(p0: PackedFloat32Array, p1: PackedFloat32Array, p2: PackedFloat32Array, p3: PackedFloat32Array, t: float) -> PackedFloat32Array:
	var out := p1.duplicate()
	for i in size:
		out[i] = cubic_interpolate(p1[i], p2[i], p0[i], p3[i], t)
	return out


## Turns that are the same but counted once more round come near the ones of `to`, so nothing turns the long way.
static func unwind(from: PackedFloat32Array, to: PackedFloat32Array) -> void:
	for i: int in [YAW, AIM, FLAT, LOOK, TUMBLE, ROUND]:
		from[i] += roundf((to[i] - from[i]) / 360.0) * 360.0
	# the same way of a weapon can be said in two ways, over the front or over the back: the one nearer to `to`
	var other := from[AIM] + 180.0
	other += roundf((to[AIM] - other) / 360.0) * 360.0
	var deep := 180.0 - from[DEEP]
	deep += roundf((to[DEEP] - deep) / 360.0) * 360.0
	var here := from[DEEP] + roundf((to[DEEP] - from[DEEP]) / 360.0) * 360.0
	if absf(to[AIM] - other) + absf(to[DEEP] - deep) < absf(to[AIM] - from[AIM]) + absf(to[DEEP] - here):
		from[AIM] = other
		from[DEEP] = deep
	else:
		from[DEEP] = here


## Where a weapon points: x ahead, y up, z near.
static func way(aim: float, deep: float) -> Vector3:
	var a := deg_to_rad(aim)
	var d := deg_to_rad(deep)
	return Vector3(cos(d) * cos(a), cos(d) * sin(a), sin(d))


## The other way round -> [aim, deep]
static func aim_of(v: Vector3) -> Vector2:
	var u := v.normalized()
	return Vector2(rad_to_deg(atan2(u.y, u.x)), rad_to_deg(asin(clampf(u.z, -1.0, 1.0))))


## The same pose for one who looks the other way. Blended back to 0 it is a true turn: she shows her front while she turns.
static func mirrored(a: PackedFloat32Array) -> PackedFloat32Array:
	var p := a.duplicate()
	for i: int in [HIPS, HAND_R, HAND_L, ELBOW_R, ELBOW_L, FOOT_R, FOOT_L, LEAN, BEND, TWIST, TUMBLE]:
		p[i] = -p[i]
	for i: int in [YAW, LOOK, AIM, FOOT_R + 4, FOOT_L + 4]:
		p[i] = 180.0 - p[i]
	return p


static func vec2(p: PackedFloat32Array, i: int) -> Vector2:
	return Vector2(p[i], p[i + 1])


static func vec(p: PackedFloat32Array, i: int) -> Vector3:
	return Vector3(p[i], p[i + 1], p[i + 2])


static func put(p: PackedFloat32Array, i: int, v: Vector3) -> void:
	p[i] = v.x
	p[i + 1] = v.y
	p[i + 2] = v.z


## The text: a line  "pose reed_1.wind"  begins a pose, the lines under it say what is other than usual, or other than in  "like <pose>".
##   yaw 60          yaw +20 is 20 more than in the pose it is like
## told: plain sentences about what could not be read. -> {name: {"p": numbers, "face": word, "steps": number, "hold": number}}
##   steps 12   hold 30          in an act (name.1, name.2 ...): so long he goes to this pose, so long he stays in it; hold -1: until something else happens
##   with flask                in an act: what he has in his hands meanwhile, one of PntBody.THINGS. It has to be said in each pose of the act
## before: poses that are there already, so that a second text says only what is other in it.
static func read(text: String, told: Array[String] = [], before: Dictionary = {}) -> Dictionary:
	var out := before
	var now := {}
	var no := 0
	for raw in text.split("\n"):
		no += 1
		var bits := raw.get_slice("//", 0).strip_edges().replace("\t", " ").split(" ", false)
		if bits.is_empty():
			continue
		var word := bits[0]
		if word == "pose":
			if bits.size() != 2:
				told.append("line %d: a pose needs one name, like  pose reed_1.wind" % no)
				continue
			now = {"p": rest(), "face": "calm", "steps": 0, "hold": 0, "with": ""}
			out[bits[1]] = now
		elif now.is_empty():
			told.append("line %d: before \"%s\" a line  pose <name>  is needed" % [no, word])
		elif word == "like":
			if bits.size() == 2 and out.has(bits[1]):
				now.p = out[bits[1]].p.duplicate()
				now.face = out[bits[1]].face
			else:
				told.append("line %d: there is no pose \"%s\" above this one" % [no, bits[1] if bits.size() > 1 else ""])
		elif word == "face":
			now.face = bits[1] if bits.size() > 1 else "calm"
		elif word == "steps":
			now.steps = int(bits[1]) if bits.size() > 1 else 0
		elif word == "hold":
			now.hold = int(bits[1]) if bits.size() > 1 else 0
		elif word == "with":
			now["with"] = bits[1] if bits.size() > 1 else ""
			if not PntBody.THINGS.has(now["with"]):
				told.append("line %d: nobody can hold \"%s\". There is: %s" % [no, now["with"], ", ".join(PntBody.THINGS.keys())])
		elif not WORDS.has(word):
			told.append("line %d: a pose does not know \"%s\". It knows: %s" % [no, word, ", ".join(WORDS.keys())])
		elif bits.size() - 1 != int(WORDS[word][0]):
			told.append("line %d: %s needs %d number%s: %s" % [no, word, WORDS[word][0], "" if WORDS[word][0] == 1 else "s", WORDS[word][2]])
		else:
			for i in bits.size() - 1:
				var s := bits[i + 1]
				if not s.trim_prefix("+").is_valid_float():
					told.append("line %d: \"%s\" of %s is no number" % [no, s, word])
				elif s.begins_with("+"):
					now.p[at[word] + i] += float(s)
				else:
					now.p[at[word] + i] = float(s)
	return out

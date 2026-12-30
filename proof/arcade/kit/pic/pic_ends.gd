class_name PicEnds
extends RefCounted
## How the end of a piece goes over into the piece below its joint: a forearm runs on a little over the upper arm, a hand over the wrist.
##   PicEnds.pictures(pack) -> {Piece: Image}       each piece as it is shown
## Whoever draws with dark lines closes such an end with a line: then all stay as they are, as in the sheet python shows (raw/sheet.png).
## An end without a line melts into the piece below it, but only where that one lies below: never through to what is behind the hero.
## Judged wrongly?  "lines": true  or  false  in pack.json says it.

const BELOW: Dictionary = {"lower": "upper", "hand": "lower", "shin": "thigh", "foot": "shin", "head": "trunk"}      # piece -> what lies below its near end
const RAYS: int = 25                   # looks from the joint over the end
const LINE: float = 0.014              # of his height: a line is not broader
const DARK: float = 0.45               # of the light of what it closes in
const MOST: float = 0.7                # of the looks that must meet a line


static func pictures(pack: PicPack) -> Dictionary:
	var out := {}
	var ends: Array[Array] = []            # [piece, piece below]
	var closed := 0
	for id: String in pack.pieces:
		var p: PicPack.Piece = pack.pieces[id]
		out[p] = p.image
		if BELOW.has(id.trim_suffix("_f")):
			ends.append([p, pack.piece(BELOW[id.trim_suffix("_f")], "_f" if id.ends_with("_f") else "")])
			closed += int(has_line(pack, p.image, p.from, -_way(pack, p)))
	if pack.lines if pack.lines != null else closed * 2 > ends.size():
		return out
	for e in ends:
		out[e[0]] = _melted(e[0].image, e[0].from, -_way(pack, e[0]), e[1].image, e[1].to, _way(pack, e[1]).angle() - _way(pack, e[0]).angle())
	return out


## The way of the bone in the picture: for the neck and the trunk upwards, for all others down to the next joint.
static func _way(pack: PicPack, p: PicPack.Piece) -> Vector2:
	match p.on:
		"head": return Vector2.UP
		"foot": return Vector2.DOWN
		"hand": return pack.palm("_f" if p.name.ends_with("_f") else "").normalized()
	return (p.to - p.from).normalized()


## Is the end that lies beyond the joint closed with a dark line?
static func has_line(pack: PicPack, image: Image, joint: Vector2, way: Vector2) -> bool:
	var broad := pack.height * LINE
	var met := 0
	for i in RAYS:
		var ray := way.rotated(lerpf(-1.2, 1.2, i / (RAYS - 1.0)))
		var far := 0.0
		while _light(image, joint + ray * (far + 1.0)) >= 0.0:
			far += 1.0
		var line := INF
		for k in ceili(broad):
			line = minf(line, _light(image, joint + ray * maxf(far - k, 0.0)))
		met += int(line < DARK * _light(image, joint + ray * maxf(far - broad * 2.5, 0.0)))
	return met >= RAYS * MOST


## How light the picture is there, below 0: nothing there.
static func _light(image: Image, at: Vector2) -> float:
	var q := Vector2i(at.floor())
	if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(q):
		return -1.0
	var c := image.get_pixelv(q)
	return c.get_luminance() if c.a > 0.5 else -1.0


## Behind the joint the picture gets ever thinner, as far as the other one covers what is behind it.
static func _melted(image: Image, joint: Vector2, way: Vector2, other: Image, its_joint: Vector2, turn: float) -> Image:
	var out: Image = image.duplicate()
	var size := Vector2(image.get_size())
	var far := 1.0
	for corner: Vector2 in [Vector2.ZERO, Vector2(size.x, 0), Vector2(0, size.y), size]:
		far = maxf(far, (corner - joint).dot(way))
	var there := Rect2i(Vector2i.ZERO, other.get_size())
	for y in image.get_height():
		for x in image.get_width():
			var d := Vector2(x + 0.5, y + 0.5) - joint
			var gone := d.dot(way) / far
			if gone <= 0.0:
				continue
			var q := Vector2i((its_joint + d.rotated(turn)).floor())
			if there.has_point(q) and other.get_pixelv(q).a > 0.98:
				var c := image.get_pixel(x, y)
				c.a *= 1.0 - gone
				out.set_pixel(x, y, c)
	return out

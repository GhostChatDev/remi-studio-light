class_name MtrMatter
extends RefCounted
## One matter a hand can turn into: its painted sheets and how it moves, falls and breaks.
##   MtrMatter.open("ice")          MtrMatter.names()          the six of the kit, and those a game painted for itself in res://art/matter (they win)
## Sheets are painted by tools/pictures/mtr_make.py of the studio. A new one says "like": the one of the six whose numbers below it takes; "feel" in its own json changes single ones.
## Lengths are body heights of the hero, times are steps of 1/60 second.

const KIT: String = "res://kit/matter/sheets"
const OWN: String = "res://art/matter"
const KIND: String = "matter"
const VERSION: int = 1
const ORDER: Array[String] = ["ice", "water", "fire", "earth", "wind", "light"]

## own_light  0 to 1: how little night and shade change it          lag   how much its point hangs back when the arm swings, 0 to 1 (0: hard, it never bends)
## holds      steps each of the four pictures of the blade stays   runs  parts of the arm's pattern that go to the fingers in a step
## grows      body heights the arm gets thicker by it              form  0 to 1: how dark the side away from the light is
## gloss      how hard the light glints on it                       edge  how bright the creeping border is
## rim        [which of its five tones, how much]: what its outline on the arm turns to
## falls      what comes off it: every: steps between two; fast: body heights a step, out of the arm; fall: body heights a step and step (below 0 it rises); drag: part of its speed kept;
##            sway: body heights it swings to the sides; spin: radians a step; lasts: steps; large: body heights
## breaks     way: "pieces", "splash" or "whirl"; fast, up, fall, drag, spin as above; fan: radians to each side; along: 0 away from the point, 1 all the way of the blow; tumble: radians a step it turns over;
##            large: parts of the usual size of the crust, when it is not 1; shoots: it grows piece by piece; bounce: part of its speed it springs up with again; shrinks: part of its size it loses on its way; puff: steps the torn puff is seen
const FEEL: Dictionary = {
	"ice": {"own_light": 0.34, "lag": 0.0, "holds": 9, "runs": 0.0, "grows": 0.0090, "form": 0.75, "gloss": 0.7, "edge": 0.7, "rim": [0, 0.45],
		"falls": {"every": 26, "fast": 0.0012, "fall": 0.00006, "drag": 0.985, "sway": 0.010, "spin": 0.05, "lasts": 58, "large": 0.030},
		"breaks": {"way": "pieces", "fast": Vector2(0.050, 0.105), "fan": 0.34, "along": 0.40, "up": 0.024, "fall": 0.0056, "drag": 0.915, "spin": 0.17, "tumble": 0.20, "bounce": 0.42, "shrinks": 0.20, "puff": 4, "shoots": true}},
	"water": {"own_light": 0.26, "lag": 0.5, "holds": 6, "runs": 0.010, "grows": 0.0075, "form": 0.35, "gloss": 1.0, "edge": 0.8, "rim": [0, 0.60],
		"falls": {"every": 20, "fast": 0.0010, "fall": 0.00052, "drag": 1.0, "sway": 0.0, "spin": 0.0, "lasts": 30, "large": 0.034},
		"breaks": {"way": "splash", "fast": Vector2(0.026, 0.050), "fan": 1.05, "along": 0.30, "up": 0.030, "fall": 0.0040, "drag": 0.995, "spin": 0.0, "tumble": 0.0, "bounce": 0.0, "shrinks": 0.15, "puff": 3, "large": 0.86}},
	"fire": {"own_light": 1.0, "lag": 0.5, "holds": 5, "runs": 0.016, "grows": 0.0095, "form": 0.0, "gloss": 0.0, "edge": 1.0, "rim": [1, 0.90],
		"falls": {"every": 11, "fast": 0.0030, "fall": -0.00018, "drag": 0.97, "sway": 0.012, "spin": 0.0, "lasts": 34, "large": 0.034, "kinds": 3},
		"breaks": {"way": "pieces", "fast": Vector2(0.050, 0.110), "fan": 0.60, "along": 0.34, "up": 0.028, "fall": 0.0024, "drag": 0.895, "spin": 0.14, "tumble": 0.16, "bounce": 0.0, "shrinks": 0.72, "puff": 5, "large": 0.90}},
	"earth": {"own_light": 0.12, "lag": 0.0, "holds": 12, "runs": 0.0, "grows": 0.0110, "form": 0.70, "gloss": 0.0, "edge": 0.25, "rim": [0, 0.45],
		"falls": {"every": 24, "fast": 0.0008, "fall": 0.00075, "drag": 1.0, "sway": 0.0, "spin": 0.16, "lasts": 24, "large": 0.030},
		"breaks": {"way": "pieces", "fast": Vector2(0.026, 0.055), "fan": 0.50, "along": 0.50, "up": 0.018, "fall": 0.0058, "drag": 0.945, "spin": 0.08, "tumble": 0.05, "bounce": 0.16, "shrinks": 0.10, "puff": 5, "large": 0.86}},
	"wind": {"own_light": 0.32, "lag": 0.6, "holds": 5, "runs": 0.014, "grows": 0.0070, "form": 0.55, "gloss": 0.0, "edge": 0.7, "rim": [0, 0.80],
		"falls": {"every": 30, "fast": 0.0060, "fall": 0.00004, "drag": 0.975, "sway": 0.022, "spin": 0.09, "lasts": 60, "large": 0.036},
		"breaks": {"way": "whirl", "fast": Vector2(0.20, 0.30), "fan": 0.0, "along": 0.0, "up": 0.0, "fall": 0.0135, "drag": 0.93, "spin": 0.15, "tumble": 0.20, "bounce": 0.0, "shrinks": 0.0, "puff": 3}},
	"light": {"own_light": 1.0, "lag": 0.0, "holds": 6, "runs": 0.008, "grows": 0.0095, "form": 0.0, "gloss": 0.0, "edge": 1.0, "rim": [1, 0.85],
		"falls": {"every": 16, "fast": 0.0024, "fall": 0.0, "drag": 0.96, "sway": 0.004, "spin": 0.0, "lasts": 44, "large": 0.034},
		"breaks": {"way": "pieces", "fast": Vector2(0.040, 0.078), "fan": 0.10, "along": 0.34, "up": 0.0, "fall": 0.0, "drag": 0.950, "spin": 0.0, "tumble": 0.0, "bounce": 0.0, "shrinks": 0.30, "puff": 2, "large": 0.92}},
}

static var _open: Dictionary = {}

var name: String = ""
var like: String = "ice"
var feel: Dictionary = {}
var tones: Array[Color] = []
var sheet: Texture2D
var skin: Texture2D
var size: Vector2 = Vector2.ONE             # of the sheet, px
var px: float = 1.0                        # px of the sheet for one unit (a picture of the blade is 512 units long)
var rects: Dictionary = {}                 # word -> Rect2 or Array[Rect2], px
var pieces: Array[Dictionary] = []         # {at: Rect2, home: Vector2 (parts of the crust, from the point that was struck), axis: radians its long way lies, of}


static func names() -> Array[String]:
	var out: Array[String] = ORDER.duplicate()
	for f in DirAccess.get_files_at(OWN) if DirAccess.dir_exists_absolute(OWN) else PackedStringArray():
		if f.ends_with(".json") and not f.get_basename() in out:
			out.append(f.get_basename())
	return out


static func has(which: String) -> bool:
	return FileAccess.file_exists("%s/%s.json" % [OWN, which]) or FileAccess.file_exists("%s/%s.json" % [KIT, which])


## null, and a line in the log, when there is none of this name.
static func open(which: String) -> MtrMatter:
	if _open.has(which):
		return _open[which]
	var folder := OWN if FileAccess.file_exists("%s/%s.json" % [OWN, which]) else KIT
	var file := "%s/%s.json" % [folder, which]
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	if not j is Dictionary or j.get("kind", "") != KIND or int(j.get("version", 0)) != VERSION:
		push_error("MtrMatter: there is no matter \"%s\" (%s). There is: %s" % [which, file, ", ".join(names())])
		return null
	var m := MtrMatter.new()
	m.name = which
	m.like = j.get("like", which)
	m.feel = (FEEL.get(m.like, FEEL.ice) as Dictionary).duplicate(true)
	m.feel.merge(j.get("feel", {}), true)
	for c: String in j.tones:
		m.tones.append(Color(c))
	m.px = j.px
	m.size = Vector2(j.sheet[0], j.sheet[1])
	for word: String in ["blade", "grown", "burst", "bed", "bits", "spot", "lump", "sprout", "puff", "glow"]:
		if j.has(word):
			m.rects[word] = (j[word] as Array).map(_rect) if j[word][0] is Array else _rect(j[word])
	for p: Dictionary in j.get("pieces", []):
		m.pieces.append({"at": _rect(p.at), "home": Vector2(p.home[0], p.home[1]), "axis": float(p.axis), "of": int(p.of)})
	m.sheet = _soft("%s/%s.webp" % [folder, which])
	m.skin = _soft("%s/%s_skin.webp" % [folder, which])
	_open[which] = m
	return m


static func forget() -> void:
	_open.clear()


static func _rect(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])


## The picture with its smaller copies, however it was imported: a hero is often shown a quarter as large as it was painted.
static func _soft(file: String) -> Texture2D:
	var t := load(file) as Texture2D
	if t == null:
		return null
	var i := t.get_image()
	if i == null or i.has_mipmaps():
		return t
	i = i.duplicate()
	if i.is_compressed():
		i.decompress()
	i.generate_mipmaps()
	return ImageTexture.create_from_image(i)


func part(word: String, nth: int = 0) -> Rect2:
	var r: Variant = rects.get(word, Rect2())
	return r if r is Rect2 else (r as Array)[posmod(nth, (r as Array).size())]


## The light of the place on it: what shines by itself keeps its own.
func lit(room: Color) -> Color:
	var c := room.lerp(Color.WHITE, float(feel.own_light))
	return Color(c, 1.0)

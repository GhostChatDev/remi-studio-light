class_name PicPack
extends RefCounted
## A hero as one picture in pieces: opens the folder that tools/pictures/hero.py made (pack.json and a PNG for each piece) and gives his bones
## to the kit draw, so that every move of DrwMoves fits him as it is.
##   var pack := PicPack.open("res://art/hero")
##   if not pack.problems.is_empty(): print(pack.problems[0])       one clear line for each thing that is wrong; is_whole(): he can be shown
##   var body := pack.body(300.0)                                   a DrwBody, 300 px tall
##   DrwTake.of(body, DrwMoves.move("run"))                         and he runs
## Px of the picture, y down, looking right. Which pieces there are and what the numbers mean: "The pack" in chapter 43.

const KIND: String = "studio picture pack"
const VERSION: int = 1
const NEEDED: Array[String] = ["head", "trunk", "upper", "lower", "hand", "thigh", "shin", "foot"]
const BONES: Array[String] = ["thigh", "shin", "upper", "lower"]
const JOINTED: Array[String] = ["trunk", "upper", "lower", "thigh", "shin", "weapon", "cloth"]     # these need a second joint, "to"
## How a hanging piece behaves if the pack does not say it (the words of DrwCloth; "back": radians it swings back at most). A name of its own: like
## "tail", behind him; one line in `notes` says so, and that  "over": "trunk"  at the piece in pack.json lays it over a piece.
const CLOTH: Dictionary = {
	"tail": {"pieces": 5, "weight": 1.6, "out": [-1.0, 0.45], "stiff": 0.08},
	"hair": {"pieces": 4, "weight": 1.3, "out": [-0.8, 0.8], "stiff": 0.16},
	"scarf": {"pieces": 6, "weight": 1.0, "out": [-1.0, 0.3], "stiff": 0.08},
	"cape": {"pieces": 5, "weight": 1.2, "out": [-0.5, 1.0], "stiff": 0.14},
	"coat": {"pieces": 4, "weight": 1.2, "out": [-0.3, 1.0], "stiff": 0.16},
	"sash": {"pieces": 5, "weight": 1.2, "out": [-0.4, 1.0], "stiff": 0.08},
	"beard": {"pieces": 3, "weight": 1.5, "out": [0.2, 1.0], "stiff": 0.3, "back": 0.6},
	"plume": {"pieces": 4, "weight": 1.2, "out": [-1.0, -0.4], "stiff": 0.22}}


class Piece:
	var name: String
	var on: String                         # head, trunk, upper, lower, hand, thigh, shin, foot, weapon, cloth
	var image: Image
	var texture: Texture2D
	var from: Vector2                      # px in the picture
	var to: Vector2
	var more: Dictionary                   # all that pack.json says about it


var folder: String
var name: String = ""
var height: float = 1.0                    # px of the picture, crown to sole
var pieces: Dictionary = {}                # name -> Piece
var bones: Dictionary = {}
var problems: Array[String] = []           # an empty list: a finished hero
var notes: Array[String] = []              # what this kit had to guess
var lines: Variant = null                  # is he drawn with dark lines? true, false, or null: PicEnds looks for itself
var _json: Dictionary = {}
var _whole: bool = false


static func open(path: String) -> PicPack:
	var pack := PicPack.new()
	pack.folder = path
	pack._read()
	return pack


## Can he be shown and moved? Problems that python found, such as a pink rim, leave him whole.
func is_whole() -> bool:
	return _whole


func has(piece: String) -> bool:
	return pieces.has(piece)


## The piece of a side: the far one, "arm_f", if it was painted, else the near one.
func piece(which: String, side: String = "") -> Piece:
	return pieces.get(which + "_f") if side == "_f" and pieces.has(which + "_f") else pieces.get(which)


## The number of px of the picture that become one px of a hero so tall.
func scale_for(tall: float) -> float:
	return tall / height


# --- reading ----------------------------------------------------------------------------------------------------------------------

func _read() -> void:
	var file := folder.path_join("pack.json")
	if not FileAccess.file_exists(file):
		problems.append("%s is not there: make the pack with tools/pictures/hero.py" % file)
		return
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not json is Dictionary or json.get("kind", "") != KIND:
		problems.append("%s is not a picture pack: its \"kind\" must be \"%s\"" % [file, KIND])
		return
	if int(json.get("version", 0)) != VERSION:
		problems.append("%s has version %s, this kit reads version %d: take the newer kit/pic, or make the pack again with the tools of this studio" % [file, json.get("version", "?"), VERSION])
		return
	_json = json
	name = json.get("name", folder.get_file())
	bones = json.get("bones", {})
	lines = json.get("lines")
	for id: String in json.get("pieces", {}):
		_piece(id, json.pieces[id])
	var lacks := NEEDED.filter(func(id: String) -> bool: return not pieces.has(id))
	if not lacks.is_empty():
		problems.append("%s lacks the pieces %s: ask the picture maker for them" % [folder, ", ".join(lacks)])
	var short := BONES.filter(func(id: String) -> bool: return float(bones.get(id, 0.0)) <= 0.0)
	if not short.is_empty():
		problems.append("%s: \"bones\" does not say how long these are: %s" % [file, ", ".join(short)])
	if json.get("faces", "right") != "right":
		problems.append("%s: the hero must look right in the picture" % folder)
	_whole = problems.is_empty()
	if _whole:
		_measure()
	for said: Variant in json.get("problems", []):
		problems.append("%s: %s" % [folder, said if said is String else ", ".join((said as Dictionary).values()) if said is Dictionary else str(said)])


func _piece(id: String, data: Dictionary) -> void:
	var p := Piece.new()
	p.name = id
	p.on = data.get("on", id.trim_suffix("_f"))
	p.more = data
	if id == "beard" and p.on == "head" and data.has("to"):        # it sways a little
		p.on = "cloth"
		p.more = data.merged({"hangs": "head"})
	if p.on == "cloth" and not CLOTH.has(id.trim_suffix("_f")) and not data.has("over"):
		notes.append("%s: I don't know how a \"%s\" hangs, so it hangs behind him like long hair. Does it lie before him, write \"over\": \"trunk\" at this piece in pack.json. Names I know: %s" % [folder, id, ", ".join(CLOTH.keys())])
	var file := folder.path_join(data.get("file", id + ".png"))
	if ResourceLoader.exists(file):
		p.texture = load(file)
		p.image = p.texture.get_image()
	elif FileAccess.file_exists(file):         # made a moment ago, not imported yet
		p.image = Image.load_from_file(file)
	if p.image == null:
		problems.append("%s is not there" % file)
		return
	if p.image.is_compressed():
		p.image.decompress()
	p.image.convert(Image.FORMAT_RGBA8)
	if not data.has("from") or p.on in JOINTED and not data.has("to"):
		problems.append("%s: %s has no joint \"%s\"" % [folder, id, "to" if data.has("from") else "from"])
		return
	p.from = _v(data.from)
	p.to = _v(data.to) if data.has("to") else p.from
	pieces[id] = p


## What the pictures say better than the list of bones: how thick the sole is, where the toes end, how high the middle of the head lies.
func _measure() -> void:
	var foot: Piece = pieces.foot
	var sole := solid(foot.image)
	bones = bones.duplicate()
	bones.ankle = maxf(sole.end.y - foot.from.y, 1.0)
	bones.heel = minf(sole.position.x - foot.from.x, -1.0)
	bones.toe = maxf(sole.end.x - foot.from.x, 2.0)
	bones.ball = bones.toe * 0.56
	var head: Piece = pieces.head
	var skull := solid(head.image)
	bones.middle = Vector2(skull.get_center().x, skull.position.y + (head.from.y - skull.position.y) * 0.5) - head.from      # of the head, from the neck
	bones.neck = bones.get("neck", [0.0, -float(bones.get("trunk", height * 0.24))])
	for joint: Array in [["shoulder_n", 0.0, 0.88], ["shoulder_f", 0.04, 0.88], ["hip_n", 0.0, 0.0], ["hip_f", 0.03, 0.0]]:
		if not bones.has(joint[0]):
			bones[joint[0]] = [height * float(joint[1]), float(bones.neck[1]) * float(joint[2])]
	bones.palm = palm("").length()
	height = bones.thigh + bones.shin + bones.ankle - float(bones.neck[1]) + (head.from.y - skull.position.y)


## From the wrist to the middle of the fist, px of the picture: its joint "to", or the middle of the picture.
func palm(side: String) -> Vector2:
	var hand := piece("hand", side)
	return hand.to - hand.from if hand.to != hand.from else solid(hand.image).get_center() * 1.0 - hand.from


# --- the body of the kit draw -------------------------------------------------------------------------------------------------------

## His bones and cloth for DrwMove, DrwTake and DrwCloth, for a hero so many px tall.
func body(tall: float) -> DrwBody:
	var k := scale_for(tall)
	var b := {"head_size": 1.0}
	for id: String in ["thigh", "shin", "ankle", "upper", "heel", "ball"]:
		b[id] = float(bones[id]) * k
	b.lower = (float(bones.lower) + float(bones.palm)) * k         # to the middle of the fist: there he holds the weapon, there a blow lands
	b.toe = b.ball                                                 # his toes bend: they stay flat while the heel comes up
	for id: String in ["neck", "shoulder_n", "shoulder_f", "hip_n", "hip_f"]:
		b[id] = [float(bones[id][0]) * k, float(bones[id][1]) * k]
	b.head = (bones.middle as Vector2).length() * k
	b.head_size = maxf(tall - (b.thigh + b.shin + b.ankle - b.neck[1] + b.head), 1.0) / 9.0
	var armed := pieces.has("weapon")
	var weapon: Piece = pieces.get("weapon")
	b.reach = weapon.from.distance_to(weapon.to) * k if armed else float(bones.palm) * k
	b.grip = -minf(5.0 * tall / 72.0, weapon.from.x * 0.7 * k) if armed else 0.0
	var data := {"bones": b, "ramps": {}, "order": [], "groups": {}, "cloth": {}}
	if not armed:
		data.tip = ["hand_n", b.reach, 0]
	for id: String in pieces:
		if pieces[id].on == "cloth":
			data.cloth[id] = _cloth(pieces[id], k, b.head_size)
	return DrwBody.make(data)


func _cloth(p: Piece, k: float, head_size: float) -> Dictionary:
	var c: Dictionary = (CLOTH.get(p.name.trim_suffix("_f"), CLOTH.tail) as Dictionary).duplicate()
	for word: String in c:
		c[word] = p.more.get(word, c[word])
	c.on = p.more.get("hangs", "trunk")
	c.long = p.from.distance_to(p.to) * k
	var at := _v(p.more.get("at", [0, 0])) * k                     # from the joint of the piece it hangs on; kit draw counts from the middle of the head
	if c.on == "head":
		at = (at - (bones.middle as Vector2) * k) / head_size
	c.at = [at.x, at.y]
	return c


## The part of a picture that is more there than not: its soft edge does not count.
static func solid(image: Image) -> Rect2i:
	var alpha := image.get_data()
	var w := image.get_width()
	var out := Rect2i()
	for y in image.get_height():
		var a := 0
		while a < w and alpha[(y * w + a) * 4 + 3] < 128:
			a += 1
		if a == w:
			continue
		var b := w - 1
		while alpha[(y * w + b) * 4 + 3] < 128:
			b -= 1
		var row := Rect2i(a, y, b - a + 1, 1)
		out = row if not out.has_area() else out.merge(row)
	return out


static func _v(a: Array) -> Vector2:
	return Vector2(a[0], a[1])

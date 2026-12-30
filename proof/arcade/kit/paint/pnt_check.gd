class_name PntCheck
extends RefCounted
## Says in plain words what is wrong with a painted figure, its poses and its own drawings. Needs no screen.
##   for line in PntCheck.figure(PntFigure.open("res://art/kesra"), {"blows": ["reed_1"], "rows": [["reed_1", "reed_2"]], "back": Color("#3a4a50"), "picture": an Image of the room}): print(line)
## As a command:  godot --headless -s res://kit/paint/tools/check.gd -- figure=res://art/kesra list=res://kit/combo/data/hero.json back=#3a4a50

const OPEN_JOINT: float = 0.012            # body heights between two bones that belong together
const HAND_OFF: float = 0.055              # the far palm is so far from the shaft it should hold
const NOTE: String = "made_of.txt"
const TRUNK: float = 0.070                 # a trunk is so thick from its middle, before and behind; at the sides it is thicker
const FLOOR: float = 0.012                 # a standing foot may be so far in or over the floor
const PAINT_MOST: int = 1024               # px, a side of the paint
const FILE_MOST: int = 1200 * 1024         # bytes of its two files together
const POINTS_MOST: int = 40000
const NEAR_TONE: float = 0.16              # colours that lie nearer than this can't be told apart at a glance
const WEAK_SHARE: float = 0.55             # so much of the paint may be like the background
const SAME_WAY: float = 0.16               # body heights the middle of hands, blade and head must move from the wind-up to the contact
const SAME_BLACK: float = 0.55             # two contacts of one row may share so much of their black outline
const CELL: float = 40.0                   # px of a body height in these outlines
const FIELD: Vector2i = Vector2i(144, 108)
const LIGHTER: float = 0.20                # so much lighter or darker than what is behind it an outline must be
const CLEAR_SHARE: float = 0.66            # on so much of its length. The dark line round him and the rim come on top of that
const ON_FLOOR: Array[String] = ["roll", "ko"]       # in these he lies on the floor: nothing between him and it
const NEEDS: Array[String] = ["stand", "stand_b"]
const FACES: Array[String] = ["blink", "talk", "smile", "worry", "effort", "wide"]


static func figure(fig: PntFigure, with: Dictionary = {}) -> Array[String]:
	var told: Array[String] = []
	told.append_array(fig.problems)
	if not fig.is_whole():
		return told
	told.append_array(size(fig))
	told.append_array(outline(fig, with.get("back", Color(0, 0, 0, 0))))
	if with.has("picture"):
		told.append_array(before(fig, with.picture))
	if fig.kind != "person":
		return told
	for s in FACES:
		if not s in fig.shapes:
			told.append("the face can't %s: its shape is missing, make the figure again" % s)
	var m := PntMoves.new(fig)
	told.append_array(m.problems)
	told.append_array(portraits(fig))
	told.append_array(poses(fig, m.book))
	told.append_array(blows(fig, m.book, with.get("blows", [])))
	told.append_array(contacts(fig, m.book, with.get("rows", [])))
	told.append_array(clips(fig, with.get("blows", [])))
	var own := PntPictures.of(fig.folder, 240.0)
	if own != null:
		told.append_array(own.problems)
		own.free()
	return told


static func size(fig: PntFigure) -> Array[String]:
	var told: Array[String] = []
	var side := maxi(fig.paint.get_width(), fig.paint.get_height())
	if side > PAINT_MOST:
		told.append("too large: its paint is %d px wide, that is %.1f MB in memory. Write  picture: %d  in its text file" % [side, fig.bytes() / 1048576.0, PAINT_MOST])
	var files := 0
	for f in ["figure.json", "paint.webp"]:
		var file := FileAccess.open(fig.folder.path_join(f), FileAccess.READ)
		files += file.get_length() if file != null else 0
	if files > FILE_MOST:
		told.append("too large: its files have %d KB, %d KB is the most" % [files / 1024, FILE_MOST / 1024])
	var points := 0
	for m: ArrayMesh in [fig.face, fig.body]:
		points += m.surface_get_array_len(0) if m != null else 0
	if points > POINTS_MOST:
		told.append("too large: %d points, %d is the most for weak machines" % [points, POINTS_MOST])
	return told


## How much of its paint is hard to tell from the background: like it in light and in colour.
static func outline(fig: PntFigure, back: Color) -> Array[String]:
	var told: Array[String] = []
	if back.a <= 0.0:
		return told
	var img: Image = fig.paint.get_image()
	img = img.duplicate()
	img.clear_mipmaps()
	img.resize(64, 64, Image.INTERPOLATE_BILINEAR)
	var like := 0
	for y in 64:
		for x in 64:
			var c := img.get_pixel(x, y)
			if absf(c.get_luminance() - back.get_luminance()) < NEAR_TONE * 0.75 and Vector3(c.r - back.r, c.g - back.g, c.b - back.b).length() < NEAR_TONE * 1.7:
				like += 1
	var share := like / 4096.0
	if share > WEAK_SHARE:
		told.append("weak outline: %d %% of it has nearly the colour of the background #%s. Give it a brighter rim (PntSkin.light), or other clothes" % [roundi(share * 100), back.to_html(false)])
	return told


static func poses(fig: PntFigure, book: Dictionary) -> Array[String]:
	var told: Array[String] = []
	for n in NEEDS:
		if not book.has(n):
			told.append("the pose \"%s\" is missing" % n)
	var s := PntSolve.new(fig)
	for name: String in book:
		if "." in name and not name.begins_with("blow.") and book.has("blow.hit"):
			continue                             # a foe has one blow of its own, the hero's he never uses
		var p: PackedFloat32Array = book[name].p
		s.ground = false
		s.pose(p)
		var gap := joint(fig, s, absf(p[PntPose.LONG]) * 0.2)
		if gap != "":
			told.append("%s: joint open at %s" % [name, gap])
		if fig.id.has("weapon") and p[PntPose.BOTH] > 0.9:
			var off := s._palm("l") - s._palm("r")
			off -= s.weapon_way * off.dot(s.weapon_way)
			if off.length() > HAND_OFF:
				told.append("%s: the far hand does not reach the shaft, %.2f body heights are missing. Change grip, twist or hand_r, or write  both 0" % [name, off.length()])
		if p[PntPose.TUMBLE] == 0.0:
			for side: String in ["r", "l"]:
				var k: int = PntPose.FOOT_R if side == "r" else PntPose.FOOT_L
				if p[k + 1] < 0.0:
					told.append("%s: foot_%s is %.2f under the floor" % [name, side, -p[k + 1]])
				elif p[k + 1] == 0.0 and p[k + 3] == 0.0:
					var sole: float = s.place("foot_" + side).y - fig.at[fig.id["foot_" + side]].y
					if absf(sole) > FLOOR:
						told.append("%s: foot_%s should stand, but it hangs %.2f %s the floor: the hips are too %s for this step" % [name, side, absf(sole), "over" if sole > 0 else "under", "high" if sole > 0 else "low"])
	return told


## "" or where two bones that belong together came apart. stretched: so much an arm is drawn out on purpose.
static func joint(fig: PntFigure, s: PntSolve, stretched: float = 0.0) -> String:
	for i in fig.names.size():
		var p := fig.parent[i]
		if p < 0 or fig.names[i] == "weapon" or fig.names[i].begins_with("plate"):
			continue
		var there := s.spot[p] + s.turn[p] * ((fig.at[i] - fig.at[p]) * s.size[p])
		if fig.names[i].get_slice("_", 0) in ["hand", "lower", "shin", "foot"]:
			if s.size[p] != 1.0:                  # a stretched arm carries its hand along
				continue
		elif not fig.names[i].get_slice("_", 0) in ["spine", "belly", "chest", "neck", "head", "clav", "upper", "thigh", "toes"]:
			continue
		if there.distance_to(s.spot[i]) > OPEN_JOINT + stretched:
			return "%s (%.2f body heights)" % [fig.names[i], there.distance_to(s.spot[i])]
	return ""


## Of what paint and body the portraits in his folder "faces" were made; tools/portrait.gd writes it there.
static func made_of(folder: String) -> String:
	return "paint %s\nfigure %s\n" % [FileAccess.get_md5(folder.path_join("paint.webp")), FileAccess.get_md5(folder.path_join("figure.json"))]


## Portraits that show an older paint than he wears.
static func portraits(fig: PntFigure) -> Array[String]:
	var told: Array[String] = []
	var faces := fig.folder.path_join("faces")
	if fig.kind != "person" or not DirAccess.dir_exists_absolute(faces) or not FileAccess.file_exists(fig.folder.path_join("paint.webp")):      # in an exported game the sources are not there
		return told
	var again := "Make them again: godot --rendering-driver opengl3 -s res://kit/paint/tools/portrait.gd -- figure=%s" % fig.folder
	if not FileAccess.file_exists(faces.path_join(NOTE)):
		told.append("faces: nobody knows of which paint they were made. %s" % again)
	elif FileAccess.get_file_as_string(faces.path_join(NOTE)) != made_of(fig.folder):
		told.append("faces: they are older than the paint or the body. %s" % again)
	return told


## How deep the end of the shaft behind the hands sits in his trunk or comes out of its back, body heights; 0: it does not.
static func through(fig: PntFigure, s: PntSolve) -> float:
	if not fig.id.has("weapon"):
		return 0.0
	var w: int = fig.id.weapon
	var butt := s.spot[w] + s.turn[w] * Vector3(0, fig.weapon_ends().x * s.size[w], 0)
	var got := Geometry3D.get_closest_points_between_segments(butt, s._palm("r"), s.place("hips") + s.turn[fig.id.hips] * Vector3(0, 0.06, 0), s.place("neck"))
	return maxf(TRUNK - got[0].distance_to(got[1]), 0.0)


## Every blow needs a wind-up, a contact and an end that are poses of their own.
static func blows(fig: PntFigure, book: Dictionary, names: Array) -> Array[String]:
	var told: Array[String] = []
	var all := names.duplicate()
	var own := "blow." if book.has("blow.hit") else ""          # a foe has one blow, the hero's he never uses; who holds nothing has none
	for n: String in book:
		if names.is_empty() and fig.marks.get("holds", "none") == "none":
			break
		if book.has(n.get_slice(".", 0) + ".1"):       # an act: name.1, name.2 ... is no blow
			continue
		if "." in n and n.begins_with(own) and not n.get_slice(".", 0) in all:
			all.append(n.get_slice(".", 0))
	var drawn := PntPictures.of(fig.folder, 240.0)
	var s := PntSolve.new(fig)
	for b: String in all:
		if drawn != null and drawn.blows.has(b):
			continue
		if not book.has(b + ".hit"):
			told.append("%s: no contact picture. Write  pose %s.hit  in poses.txt of the figure; until then it uses another blow" % [b, b])
			continue
		for part: String in [".wind", ".end"]:
			if not book.has(b + part):
				told.append("%s: the pose %s is missing" % [b, b + part])
		if book.has(b + ".wind"):
			var far := _marks(s, fig, book[b + ".wind"].p, book[b + ".hit"].p)
			if far < SAME_WAY:
				told.append("%s: wind-up and contact look the same, nobody will see the blow: hands, head and blade move only %.2f body heights" % [b, far])
	if drawn != null:
		drawn.free()
	return told


## How far the middle of what the eye follows moves between two poses.
static func _marks(s: PntSolve, fig: PntFigure, a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var there: Array[Vector2] = []
	for p: PackedFloat32Array in [a, b]:
		s.pose(p)
		for bone: String in ["head", "hand_r", "hand_l"]:
			there.append(PntSolve.seen(s.place(bone)))
		there.append(PntSolve.seen(s.carried("weapon", fig.at[fig.id.weapon] + Vector3(0, 0.8, 0)) if fig.id.has("weapon") else s.place("chest")))
	var sum := 0.0
	for i in 4:
		sum += there[i].distance_to(there[i + 4])
	return sum / 4.0


# --- outlines -----------------------------------------------------------------------------------------------------------------------------

## He in black, as small as a stamp: 1 where he is. Cloth hangs as it was sewn on.
static func black(fig: PntFigure, s: PntSolve) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(FIELD.x * FIELD.y)
	var pts := fig.stamp()
	for i in pts[0].size():
		var b: int = pts[1][i]
		var q := PntSolve.seen(s.spot[b] + s.turn[b] * ((pts[0][i] - fig.at[b]) * s.size[b])) * CELL
		var x := int(q.x + 62.0)
		var y := int(q.y + FIELD.y - 14.0)
		if x < 1 or y < 1 or x > FIELD.x - 2 or y > FIELD.y - 2:
			continue
		var at := y * FIELD.x + x
		out[at] = 1
		out[at + 1] = 1
		out[at - 1] = 1
		out[at + FIELD.x] = 1
		out[at - FIELD.x] = 1
	return out


## 0: nothing in common, 1: the same picture.
static func alike(a: PackedByteArray, b: PackedByteArray) -> float:
	var both := 0
	var one := 0
	for i in a.size():
		both += a[i] & b[i]
		one += a[i] | b[i]
	return both / maxf(one, 1.0)


## rows: [["reed_1", "reed_2", ...], ...], the blows that come one after the other. No two contacts of a row may be one drawing.
static func contacts(fig: PntFigure, book: Dictionary, rows: Array) -> Array[String]:
	var told: Array[String] = []
	var seen := {}
	var s := PntSolve.new(fig)
	var said := {}
	for row: Array in rows:
		for n: String in row:
			if not seen.has(n) and book.has(n + ".hit"):
				s.pose(book[n + ".hit"].p)
				seen[n] = black(fig, s)
		for i in row.size():
			for j in i:
				var pair := [row[j], row[i]]
				if pair[0] == pair[1] or said.has(pair) or not seen.has(pair[0]) or not seen.has(pair[1]):
					continue
				said[pair] = true
				var k := alike(seen[pair[0]], seen[pair[1]])
				if k > SAME_BLACK:
					told.append("%s and %s: in black their contacts are nearly one drawing, %d %% is the same. Give one of them another way of the weapon (aim, deep) and of the body (hips, lean, yaw)" % [pair[0], pair[1], roundi(k * 100)])
	return told


# --- before a room ------------------------------------------------------------------------------------------------------------------------

## He stands in the picture of a room, 1080 px of it high, at three places. How much of his outline is lighter or darker than what lies behind it?
static func before(fig: PntFigure, picture: Image) -> Array[String]:
	var told: Array[String] = []
	var s := PntSolve.new(fig)
	if fig.kind == "person":
		s.pose(PntMoves.new(fig).get_pose("stand"))
	else:
		PntBeast.new(fig, s).step({"clip": "idle", "phase": "loop", "t": 0.0}, {"facing": 1.0}, true)
	var pts := fig.stamp()
	var paint: Image = fig.paint.get_image()
	var key := Vector3(0.45, 0.62, 0.64)
	var light := {}                             # cell -> [how bright, how near]
	for i in pts[0].size():
		var b: int = pts[1][i]
		var at: Vector3 = s.spot[b] + s.turn[b] * ((pts[0][i] - fig.at[b]) * s.size[b])
		var n: Vector3 = s.turn[b] * (pts[3][i] as Vector3)
		if n.z < -0.2:
			continue
		var cell := Vector2i((PntSolve.seen(at) * CELL * 0.75).round())
		var uv: Vector2 = pts[2][i]
		var c := paint.get_pixelv(Vector2i(clampi(int(uv.x * paint.get_width()), 0, paint.get_width() - 1), clampi(int(uv.y * paint.get_height()), 0, paint.get_height() - 1)))
		if not light.has(cell) or float(light[cell][1]) < at.z:
			light[cell] = [c.get_luminance() * lerpf(0.52, 1.06, smoothstep(-0.16, 0.16, n.dot(key))), at.z]
	var px := picture.get_height() / 1080.0
	var tall := 240.0 * float(fig.tall if fig.kind == "person" else 0.5)
	for part: float in [0.2, 0.5, 0.8]:
		var feet := Vector2(picture.get_width() * part, picture.get_height() * 0.76)
		var clear := 0
		var all := 0
		for cell: Vector2i in light:
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
				if light.has(cell + side) or light.has(cell + side * 2):
					continue
				var at := Vector2i(feet + Vector2(cell + side) / (CELL * 0.75) * tall * px)
				if at.x < 0 or at.y < 0 or at.x >= picture.get_width() or at.y >= picture.get_height():
					continue
				var behind := picture.get_pixelv(at).get_luminance()
				all += 1
				clear += 1 if absf(behind - float(light[cell][0])) / maxf(maxf(behind, light[cell][0]), 0.05) >= LIGHTER else 0
		if all > 0 and clear < all * CLEAR_SHARE:
			told.append("weak outline: at %d %% of the width of this picture only %d %% of its outline is at least %d %% lighter or darker than what is behind it. Give it lighter or darker clothes there, or a stronger rim (PntSkin.light)" % [roundi(part * 100), roundi(100.0 * clear / all), roundi(LIGHTER * 100)])
	return told


# --- step by step -------------------------------------------------------------------------------------------------------------------------

## Plays what he does, step by step, as PntSkin does it, and holds body and weapon against the floor.
static func clips(fig: PntFigure, names: Array) -> Array[String]:
	var told: Array[String] = []
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	s.ground = true
	var play := [["idle", 30], ["run", 40], ["idle", 40], ["walk", 40], ["idle", 20], ["roll", 24], ["idle", 20], ["idle", 20, -1.0], ["fall", 20], ["land", 8], ["idle", 30], ["hurt", 20], ["idle", 20]]
	for n: String in names:
		if m.has(n + ".hit") and not n in PntMoves.HELD and not n.begins_with("wing") and not n in ["lark", "whirl", "anchor", "stone"]:
			play.append([n, 24])
			play.append(["idle", 8])
	play.append(["ko", 60])
	if m.has("blow.hit"):                        # a foe never rolls
		play = play.filter(func(one: Array) -> bool: return one[0] != "roll")
	var said := {}
	for one: Array in play:
		var side: float = one[2] if one.size() > 2 else 1.0
		for i: int in one[1]:
			var t := float(i) / float(one[1])
			var state := {"clip": one[0], "phase": "loop", "t": t if one[0] != "run" else fmod(i * 0.031, 1.0), "facing": side, "state": "stand", "attack": ""}
			var how := {"facing": side, "air": one[0] == "ko" and i < 14}
			if m.has(String(one[0]) + ".hit"):
				var part := 0 if i < 6 else (1 if i < 10 else 2)
				state.merge({"clip": "sword_1", "attack": one[0], "phase": ["startup", "active", "recovery"][part], "t": [i / 6.0, (i - 6) / 4.0, (i - 10) / 14.0][part]}, true)
				how.steps = [6, 4, 14][part]
			s.ground = one[0] != "fall" and not how.air
			s.pose(m.step(state, how))
			if said.has(one[0]) or not s.ground:
				continue
			var off := against_floor(fig, s)
			if off.x < -FLOOR:
				said[one[0]] = true
				told.append("%s, step %d: a part of the body is %.2f body heights in the floor" % [one[0], i, -off.x])
			elif one[0] in ON_FLOOR and s.lowest() > FLOOR and m.now[PntPose.REST] > 0.98:
				said[one[0]] = true
				told.append("%s, step %d: he should lie on the floor, but there are %.2f body heights of air under him" % [one[0], i, s.lowest()])
			elif off.y < -FLOOR:
				said[one[0]] = true
				told.append("%s, step %d: an end of the weapon is %.2f body heights in the floor" % [one[0], i, -off.y])
	return told


## Body heights from the floor to the lowest part of the body, and to the lower end of the weapon. Below 0: in it.
static func against_floor(fig: PntFigure, s: PntSolve) -> Vector2:
	var out := Vector2(s.lowest(false), INF)
	if fig.id.has("weapon"):
		var w: int = fig.id.weapon
		var ends := fig.weapon_ends()
		for e: float in [ends.x, ends.y]:
			var q := s.spot[w] + s.turn[w] * Vector3(0, e * s.size[w], 0)
			out.y = minf(out.y, q.y - PntSolve.floor_at(q.z))
	return out


## The blows of a list of kit combo in the order in which a row plays them: [["reed_1", "reed_2", ...], ...].
static func rows_of(list: Dictionary) -> Array:
	var out := []
	for where: String in ["ground", "air"]:
		var all: Dictionary = list.get(where, {})
		for key: String in all:
			var row := []
			var parts := key.split(", ", false)
			for i in parts.size():
				var before_ := ", ".join(parts.slice(0, i + 1))
				if all.has(before_):
					row.append(all[before_])
			if row.size() > 1:
				out.append(row)
	return out

extends TestKit
## In every picture of every move of the library the joints of the hero are closed, he is all of one piece, stands on the floor and nothing of him
## is in it: a common hero, one with odd proportions, and a stout one with a big hammer and long shoes, whose hammer keeps its shape. Whether
## he is of one piece is asked without weapon and cloth. Painted small and looked at cell by cell.

const TALL: float = 90.0
const FEET: Vector2 = Vector2(110, 160)
const SIZE: Vector2i = Vector2i(230, 200)
const ODD: Dictionary = {"bones": {"thigh": 10.0, "shin": 9.0, "upper": 15.0, "lower": 14.0, "trunk": 24.0}, "wide": 1.35, "without": ["scarf", "hair"]}
const STOUT: Dictionary = {"bones": {"thigh": 9.0, "shin": 9.0, "trunk": 22.0}, "wide": 1.3, "hammer": true, "shoe": 1.7, "without": ["scarf", "hair"]}
const DEEP: float = 0.012              # body heights a thing may be in the floor: 1 px of a pixel hero

var shape: PicShape


func run() -> void:
	_all("a common hero", PicPaper.make("user://paper/sorrel"), DrwMoves.ALL.keys())
	_all("long arms, short legs, broad", PicPaper.make("user://paper/odd", ODD), ["idle", "run", "jump", "land_hard", "crouch", "hurt", "sword_1", "sword_up", "sword_final"])
	_all("a stout one with a hammer", PicPaper.make("user://paper/stout", STOUT), ["idle", "run", "skid", "land_hard", "sword_1", "sword_2", "sword_up", "sword_final"])
	_head()


func _all(who: String, folder: String, clips: Array) -> void:
	shape = PicShape.make(PicPack.open(folder), TALL)
	var book := PicRaster.Book.new(shape, 2)
	var jobs: Array[Array] = []
	for clip: String in clips:
		var move := DrwMoves.move(clip)
		var last := {}
		for i in move.length:
			last = shape.stance(move, i, last)
			if i % 2 == 0 or i == int(move.contact):
				jobs.append([clip, i, last])
	var bad: Array[String] = []
	bad.resize(jobs.size())
	var time := Time.get_ticks_msec()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(i: int) -> void: bad[i] = _whole(book, jobs[i][2]), jobs.size(), -1, true))
	var said := range(jobs.size()).filter(func(i: int) -> bool: return bad[i] != "").map(func(i: int) -> String: return "%s %d: %s" % [jobs[i][0], jobs[i][1], bad[i]])
	check(said.is_empty(), "%s: %d pictures of %d moves, no gap at a joint, in one piece, on the floor %s" % [who, jobs.size(), clips.size(), said.slice(0, 8)])
	print("TIME: %.1f ms a picture of %.0f px" % [float(Time.get_ticks_msec() - time) / jobs.size(), TALL])


## The head of a hammer is as long and as broad in every step as it was painted; only the shaft may look shorter.
func _head() -> void:
	var weapon: PicShape.Bent = shape.meshes.filter(func(m: PicShape.Bent) -> bool: return m.kind == "weapon")[0]
	var begins: float = shape.body.bones.reach * 31.0 / 47.0           # there PicPaper paints it
	var first := Array(weapon.u).find_custom(func(u: float) -> bool: return u > begins - 3.0)
	var short := 1.0
	var bad: Array[String] = []
	for clip: String in DrwMoves.ALL:
		var last := {}
		for i in DrwMoves.move(clip).length:
			last = shape.stance(DrwMoves.move(clip), i, last)
			short = minf(short, last.reach)
			var l := shape.bend(weapon, last)
			var long := l.points[first * 3 + 1].distance_to(l.points[-2])
			var broad := l.points[-3].distance_to(l.points[-1])
			if absf(long - weapon.u[-1] + weapon.u[first]) > 0.6 or absf(broad - weapon.v[2] + weapon.v[0]) > 0.6:
				bad.append("%s %d" % [clip, i])
	check(absf(shape.ground.shaft - begins) < 3.0 and bad.is_empty() and short < 0.9, "the hammer's head keeps its shape in all steps, while its shaft may look shorter (%.2f of all) %s" % [short, bad.slice(0, 6)])


## The empty string, or what is wrong: an open joint, or a part that hangs in the air.
func _whole(book: PicRaster.Book, s: Dictionary) -> String:
	var bare: Array[PicShape.Layer] = []
	var armed: Array[PicShape.Layer] = []
	for l in shape.lay(s):
		if l.mesh.kind == "weapon":
			armed.append(l)
		elif l.mesh.kind != "cloth":
			bare.append(l)
	var r := PicRaster.new(book, SIZE.x, SIZE.y, FEET)
	r.draw(armed)
	if s.floor and _lowest(r) > TALL * DEEP:
		return "his weapon is %.1f px in the floor" % _lowest(r)
	r = PicRaster.new(book, SIZE.x, SIZE.y, FEET)
	r.draw(bare)
	var w := SIZE.x * 2
	for bone: String in ["upper", "thigh"]:
		for side: String in ["_n", "_f"]:
			for joint: Vector2 in s.lines[bone + side] + [s["foot" + side], s["hand" + side]]:
				var at := Vector2i((joint + FEET) * 2)
				if r.there[at.y * w + at.x] < 0:
					return "open at %s%s %s" % [bone, side, joint.round()]
	var sole := _lowest(r)
	var stands: bool = minf(-s.pose.foot_n.y, -s.pose.foot_f.y) < 0.0001
	if not s.air and (sole > TALL * DEEP or stands and sole < TALL * -0.02):
		return "his lowest px, at %s, is %.1f px from the floor" % [bare[r.part[_last_cell(r)] - 1].mesh.part, sole]
	var image := Image.create_empty(w, SIZE.y * 2, false, Image.FORMAT_RGBA8)
	var total := 0
	for i in r.there.size():
		if r.there[i] >= 0:
			total += 1
			image.set_pixel(i % w, i / w, Color.WHITE)
	var bits := BitMap.new()
	bits.create_from_image_alpha(image)
	var parts := bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, image.get_size()), 1.0)
	var big := parts.filter(func(p: PackedVector2Array) -> bool: return absf(_area(p)) > 24.0).size()
	return "" if big == 1 and total > 1500 else "in %d parts" % big


## The lowest px that is there, from the floor. More than 0: in it.
static func _lowest(r: PicRaster) -> float:
	return float(_last_cell(r) / (r.size.x * r.cells) + 1) / r.cells - r.feet.y


static func _last_cell(r: PicRaster) -> int:
	var low := r.there.size() - 1
	while low > 0 and r.there[low] < 0:
		low -= 1
	return low


static func _area(p: PackedVector2Array) -> float:
	var out := 0.0
	for i in p.size():
		out += p[i - 1].cross(p[i]) * 0.5
	return out

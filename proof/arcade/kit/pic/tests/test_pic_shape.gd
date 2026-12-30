extends TestKit
## PicShape: his feet stand on the floor in every move of the library, far pieces are taken or borrowed, and the light stays where it is.

const TALL: float = 90.0

var shape: PicShape


func run() -> void:
	for who: Array in [["a common hero", {}], ["a broad one with short legs", {"bones": {"thigh": 10.0, "shin": 9.0, "trunk": 24.0}, "wide": 1.35}]]:
		shape = PicShape.make(PicPack.open(PicPaper.make("user://paper/feet%d" % who[1].size(), who[1])), TALL)
		_feet(who[0])
	_far()
	_order()
	_cloth()
	_ends()
	_stretches()
	_steps_over()
	_light()


func _feet(who: String) -> void:
	var deep := 0.0
	var off := 0.0
	var stood := 0
	for clip: String in DrwMoves.ALL:
		var move := DrwMoves.move(clip)
		for i in range(0, move.length, 2):
			var s := shape.stance(move, i)
			for l in shape.lay(s):
				if l.mesh.kind == "foot" and not s.air:
					var low := _lowest(l)
					deep = maxf(deep, low)
					if s.pose["foot" + l.mesh.side].y > -0.0001:
						stood += 1
						off = maxf(off, absf(low))
	check(stood > 200 and deep < TALL * 0.02 and off < TALL * 0.02, "%s: %d standing feet are on the floor, at most %.1f px off; none is in it, at most %.1f px" % [who, stood, off, deep])


## How low the sole of a foot is: the px of its picture that are really there.
func _lowest(l: PicShape.Layer) -> float:
	var sole := PackedFloat32Array()
	for i in l.mesh.u.size():
		if l.mesh.u[i] > shape.body.bones.heel and l.mesh.u[i] < float(shape.pack.bones.toe) * TALL / shape.pack.height:
			sole.append(l.points[i * 3 + 1].y)
	return Array(sole).max()


func _far() -> void:
	var folder := PicPaper.make("user://paper/own_far")
	for id: String in ["upper", "shin"]:
		DirAccess.copy_absolute(folder.path_join(id + ".png"), folder.path_join(id + "_f.png"))
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("pack.json")))
	for id: String in ["upper", "shin"]:
		json.pieces[id + "_f"] = json.pieces[id].duplicate()
		json.pieces[id + "_f"].file = id + "_f.png"
	FileAccess.open(folder.path_join("pack.json"), FileAccess.WRITE).store_string(JSON.stringify(json, "\t", false))
	var both := PicShape.make(PicPack.open(folder), TALL)
	var lit := {}                              # without hair and scarf: nobody has hung them up
	for l in both.lay(both.stance(DrwMoves.move("idle"), 0)):
		lit[l.mesh.part] = [l.mesh.piece.name, l.lights[l.lights.size() / 6 * 3 + 1]]
	check(lit.upper_f[0] == "upper_f" and lit.lower_f[0] == "lower" and lit.size() == both.meshes.size() - 2, "a far piece of its own is taken, a missing one is the near one again")
	check(lit.lower_f[1] < lit.lower_n[1] * 0.8 and lit.upper_f[1] > lit.upper_n[1] * 0.8, "the borrowed one is darker, the painted one stays as it is: %.2f, %.2f" % [lit.lower_f[1], lit.upper_f[1]])


## What lies over what: the same as in the sheet python shows to the painter of the pack (STAND in tools/pictures/pic_pack.py).
func _order() -> void:
	var one := PicShape.make(PicPack.open(PicPaper.make("user://paper/sorrel")), TALL)
	var stands := _parts(one, "idle", 0)
	check(stands.slice(stands.find("trunk")) == ["trunk", "head", "weapon", "upper_n", "lower_n", "hand_n"], "the near arm lies over his neck, the weapon in his hand: %s" % [stands])
	check(stands.find("hand_f") < stands.find("thigh_f") and stands.find("thigh_f") < stands.find("thigh_n") and stands.find("shin_n") < stands.find("trunk"), "far arm, far leg, near leg, trunk")
	var most := [0, ""]
	for clip: String in ["sword_1", "sword_2", "sword_up"]:
		for i in DrwMoves.move(clip).length:
			var s := one.stance(DrwMoves.move(clip), i)
			var arm: PackedVector2Array = s.lines.upper_n
			var parts := _parts(one, clip, i)
			if arm[1].y < arm[0].y - 0.6 * arm[0].distance_to(arm[1]):
				most[0] += 1
				most[1] += "" if parts.slice(parts.find("trunk")) == ["trunk", "weapon", "upper_n", "lower_n", "hand_n", "head"] else "%s %d %s" % [clip, i, parts]
	check(most[0] > 3 and most[1] == "", "raised it lies behind his head with the weapon, in all %d such steps: his face stays free %s" % most)
	# The hand that takes hold of the weapon too is another picture: it needs all that the others have.
	var fists := 0
	for clip: String in DrwMoves.ALL:
		for i in range(0, DrwMoves.move(clip).length, 3):
			for l in one.lay(one.stance(DrwMoves.move(clip), i)):
				fists += int(l.mesh == one.fist)
				if l.mesh.rim.size() != l.points.size() or l.mesh.uv.size() != l.points.size():
					check(false, "%s %d: %s has no place in its picture" % [clip, i, l.mesh.part])
	check(fists > 10, "with an open far hand he still grips the weapon with both: %d steps" % fists)
	check(range(24).all(func(i: int) -> bool: return not one.ground.holds(one.stance(DrwMoves.move("run"), i))), "in a run his hands only pass each other")


## Every cloth has its place: a beard before his chest, an apron over the coat, a cape behind the near leg.
func _cloth() -> void:
	var how := {"add": {"beard": {"on": "head", "hangs": "head", "at": [3.6, -2.6], "to": [0, 9]}, "cape": {}, "coat": {}, "sash": {}, "plume": {"on": "head", "hangs": "head", "at": [-1, -14], "to": [0, -10]},
		"apron": {"over": "coat"}, "banner": {}, "badge": {"on": "trunk", "at": [0, -12]}, "bracer": {"on": "lower", "at": [0, 4]}}}
	var one := PicShape.make(PicPack.open(PicPaper.make("user://paper/dressed", how)), TALL)
	var stands := one.stance(DrwMoves.move("idle"), 0)
	PicChain.hang(one, [stands] as Array[Dictionary], DrwMoves.move("idle"))
	var parts := one.lay(stands).map(func(l: PicShape.Layer) -> String: return l.mesh.part)
	check(_in_order(parts, ["foot_f", "banner", "hair", "cape", "scarf", "thigh_n", "trunk", "badge", "coat", "apron", "sash", "plume", "head", "beard", "weapon", "upper_n", "lower_n", "bracer_n", "hand_n"]),
		"every cloth has its place: %s" % [parts])
	var far := [0.0, INF]                  # radians the beard goes away from hanging; px of its tip under the chin
	for clip: String in ["run", "sword_1", "jump", "land_hard", "ko"]:
		var move := DrwMoves.move(clip)
		var stances: Array[Dictionary] = []
		for i in move.length:
			stances.append(one.stance(move, i))
		PicChain.hang(one, stances, move)
		for s in stances:
			var tip: Vector2 = s.cloth.beard[-1] - s.cloth.beard[0]
			far = [maxf(far[0], absf(angle_difference(tip.angle(), PI * 0.5 + deg_to_rad(s.lean * 0.5)))), minf(far[1], tip.y)]
	check(far[0] > 0.1 and far[0] < 0.75 and far[1] > 0.0, "his beard sways, it does not fly: %.2f radians at most, never above his chin (%.1f)" % far)


static func _in_order(parts: Array, wanted: Array) -> bool:
	var at := wanted.map(func(p: String) -> int: return parts.find(p))
	return not at.has(-1) and range(1, at.size()).all(func(i: int) -> bool: return at[i] > at[i - 1])


static func _parts(one: PicShape, clip: String, step: int) -> Array:
	return one.lay(one.stance(DrwMoves.move(clip), step)).map(func(l: PicShape.Layer) -> String: return l.mesh.part)


## A hand broader than his thin wrist, before an empty paper: nothing behind him shines through him. Who has dark lines keeps every end as it was painted.
func _ends() -> void:
	for line: float in [0.0, 0.8]:
		var pack := PicPack.open(PicPaper.make("user://paper/ends%d" % int(line * 10.0), {"wide": 0.4, "line": line}))
		var one := PicShape.make(pack, TALL)
		var kept := pack.pieces.values().all(func(p: PicPack.Piece) -> bool: return one.pictures[p] == p.image)
		check(kept == (line > 0.0), "line %.1f: his ends stay as they are: %s" % [line, kept])
		var hand: PicPack.Piece = pack.pieces.hand
		var arm: PicPack.Piece = pack.pieces.lower
		var shown: Image = one.pictures[hand]
		var holes := 0
		var melted := 0
		for y in int(hand.from.y):                 # behind the wrist; both hang straight down in their pictures
			for x in shown.get_width():
				var under := Vector2i((Vector2(x + 0.5, y + 0.5) - hand.from + arm.to).floor())
				var there := arm.image.get_pixelv(under).a if Rect2i(Vector2i.ZERO, arm.image.get_size()).has_point(under) else 0.0
				melted += int(hand.image.get_pixel(x, y).a > 0.95 and shown.get_pixel(x, y).a < 0.6)
				holes += int(hand.image.get_pixel(x, y).a > 0.95 and 1.0 - (1.0 - shown.get_pixel(x, y).a) * (1.0 - there) < 0.95)
		check(holes == 0 and (melted > 40) == (line == 0.0), "line %.1f: %d px of the hand melt into the arm, through %d one sees what is behind him" % [line, melted, holes])


## In a fast blow the arm grows a little, at the contact it is as long as it was painted.
func _stretches() -> void:
	var one := PicShape.make(PicPack.open(PicPaper.home("user://paper/sorrel")), TALL)
	var move := DrwMoves.move("sword_final")
	var arm: float = one.body.bones.upper + one.body.bones.lower
	var last := {}
	var longest := 0.0
	var at := 0.0
	for i in move.length:
		last = one.stance(move, i, last)
		var long := (last.hand_n as Vector2).distance_to(last.lines.upper_n[0]) / arm
		longest = maxf(longest, long)
		at = long if i == int(move.contact) else at
	check(longest > 1.03 and longest < 1.2 and at < 1.01, "the arm grows to %.2f of its length on the way, at the contact it has %.2f" % [longest, at])


## The lamp of the picture is up and to the left: a leg that kicks up behind must not carry its light along.
func _light() -> void:
	var one := PicShape.make(PicPack.open(PicPaper.make("user://paper/sorrel")), TALL)
	var leg: PicShape.Bent = one.meshes.filter(func(m: PicShape.Bent) -> bool: return m.part == "thigh_n")[0]
	var s := one.stance(DrwMoves.move("idle"), 0)
	var down := one.bend(leg, s, {"leg_n": PackedVector2Array([Vector2(0, -40), Vector2(0, -20), Vector2(0, -2)])})
	var up := one.bend(leg, s, {"leg_n": PackedVector2Array([Vector2(0, -40), Vector2(20, -40), Vector2(38, -40)])})
	check(absf(down.lights[12] - down.lights[14]) < 0.02, "hanging as it was painted it keeps its light")
	check(up.lights[12] > up.lights[14] + 0.2 or up.lights[14] > up.lights[12] + 0.2, "raised forward its upper side gets lighter, its lower side darker: %.2f %.2f" % [up.lights[12], up.lights[14]])


## Going over into another pose he sets his feet down in their new places, he does not drag them there.
func _steps_over() -> void:
	var a := DrwMoves.move("idle").pose(0)
	var b := DrwMoves.move("sword_up").pose(4)
	var way: float = absf(a.foot_n.x - b.foot_n.x)
	var middle := PicShape.blend(b, a, 0.5)
	check(way > 0.1 and middle.foot_n.y < -0.03 and PicShape.blend(b, a, 0.0).foot_n.y == b.foot_n.y, "a foot that goes %.2f leg lengths is lifted on its way: %.2f" % [way, middle.foot_n.y])
	check(PicShape.blend(a, a, 0.5).foot_n.y == a.foot_n.y, "one that stays, stays on the floor")

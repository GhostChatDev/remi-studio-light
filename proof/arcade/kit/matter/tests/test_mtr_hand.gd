extends TestKit
## The hand on a hero: read from his points in the very step, still in a hit stop, behind him when the arm is, on a sprite, on nothing, and on a painted figure when the kit paint is there.

var elbow := Vector2(30, -160)
var turn: float = 0.0
var behind: bool = false


func points() -> Dictionary:
	var way := Vector2.from_angle(turn)
	return {"elbow": elbow, "wrist": elbow + way * 38.0, "fist": elbow + way * 52.0, "behind": behind, "face": Vector2(10, -210)}


func run() -> void:
	await _sprite()
	await _stop()
	await _behind()
	await _alone()
	await _painted()
	await _own_light()
	await _ground()
	await _in_a_blow()
	await _sheet()


func _hero() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = PlaceholderTexture2D.new()
	root.add_child(s)
	return s


func _sprite() -> void:
	var s := _hero()
	var none := MtrHand.wear(Node2D.new(), "ice", {"points": points, "tall": 240.0, "parts": []})
	none.who.free()
	var h := MtrHand.wear(s, "ice", {"points": points, "tall": 240.0})
	var arm := s.get_node_or_null("matter_arm") as Sprite2D
	check(h != null and arm != null and arm.material is ShaderMaterial and arm.texture_filter == s.texture_filter, "one line, and the picture of the hero can turn")
	h.turns(1.0)
	await frames(MtrHand.TURNS / 2 + 1)
	check(h.share > 0.35 and h.share < 0.65, "half way after half the steps: %.2f" % h.share)
	await frames(MtrHand.TURNS)
	check(h.share == 1.0 and h.packet.count() > 0, "all of it turned, and painted in one list of %d triangles" % h.packet.count())
	check(h.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS and h.back.texture_filter == h.texture_filter, "its smaller copies are used, or it would be full of teeth when it is small")
	check(arm.material.get_shader_parameter("border") == MtrRules.border(1.0), "the shader knows where the border stands")
	var off := 0.0
	for id in MtrMatter.ORDER:
		check(h.becomes(id), "it becomes %s" % id)
		for i in 14:
			turn = sin(i * 0.9) * 1.4
			elbow = Vector2(30 + i * 3, -160 + i)
			await frames(1)
			h.step(false)
			off = maxf(off, (h.shape.line as PackedVector2Array)[0].distance_to(points().wrist))
		if float(h.matter.feel.lag) == 0.0:
			var line: PackedVector2Array = h.shape.line
			check(line[4].distance_to(Geometry2D.get_closest_point_to_segment(line[4], line[0], line[-1])) < 0.01, "%s: straight while the arm swings" % id)
	check(off == 0.0, "the blade never leaves the wrist, however the arm moves")
	h.becomes("water")
	turn = 0.0
	await frames(2)
	turn = 1.0
	h.strikes()
	await frames(2)
	var w: PackedVector2Array = h.shape.line
	check(w[6].distance_to(Geometry2D.get_closest_point_to_segment(w[6], w[0], w[-1])) < 0.01, "in the hit water is stiff as well")
	h.queue_free()
	s.queue_free()
	await frames(2)
	turn = 0.0


func _stop() -> void:
	for id in MtrMatter.ORDER:
		var s := _hero()
		var h := MtrHand.wear(s, id, {"points": points, "tall": 240.0, "share": 1.0})
		await frames(90)
		check(not h.falls.is_empty() and h.falls.size() <= MtrHand.MOST_FALLS, "%s: a few small things come off it: %d" % [id, h.falls.size()])
		ActStep.freeze(12)
		await frames(2)
		var was := [h.clock, h._ran, h.falls.duplicate(true), h.packet.points.duplicate()]
		await frames(8)
		check(was == [h.clock, h._ran, h.falls, h.packet.points], "%s: in a hit stop all of it stands still" % id)
		await frames(8)
		check(h.clock > was[0], "%s: and goes on after it" % id)
		ActStep.reset()
		s.queue_free()
		await frames(1)


func _behind() -> void:
	var s := _hero()
	var h := MtrHand.wear(s, "earth", {"points": points, "tall": 240.0, "share": 1.0})
	await frames(4)
	h.falls.clear()
	h.step(false)
	var front := h.packet.count()
	behind = true
	h.step(false)
	check(front > 20 and h.packet.count() == 0 and h._behind.count() >= front, "an arm behind him: nothing in front, all of it behind: %d, %d" % [h.packet.count(), h._behind.count()])
	check(h.back.show_behind_parent and h.back.get_index() == 0, "and that is painted before he is")
	behind = false
	h.step(false)
	check((h.material as ShaderMaterial).get_shader_parameter("face") == Vector3(10, -210, 240), "the shader is told where the face is")
	s.queue_free()
	await frames(2)
	check(not is_instance_valid(h), "it goes with him")


func _alone() -> void:
	var who := Node2D.new()
	root.add_child(who)
	var h := MtrHand.wear(who, "fire", {"points": points, "tall": 200.0, "draws": true, "share": 1.0})
	await frames(3)
	check(who.has_node("matter_arm") and who.get_node("matter_arm").material.get_shader_parameter("drawn") == 1.0, "a hero without a picture gets an arm of matter painted")
	who.queue_free()
	await frames(1)
	check(h == null or not is_instance_valid(h), "and nothing stays")


func _painted() -> void:
	if not ResourceLoader.exists("res://kit/paint/pnt_skin.gd"):
		print("NOT CHECKED: a painted figure, the kit paint is not here")
		return
	var who := Node2D.new()
	root.add_child(who)
	var skin: Node2D = (load("res://kit/paint/pnt_skin.gd") as GDScript).call("wear", who, "res://kit/paint/cast/henna", 240.0)
	await frames(3)
	var h := MtrHand.wear(skin, "ice", {"share": 1.0})
	check(h != null and h._arm != null, "a painted figure: one line and no points")
	await frames(3)
	var solve: Object = skin.get("body").get("solve")
	var wrist: Vector2 = solve.call("seen", solve.call("place", "hand_r")) * 240.0
	check((h.shape.line as PackedVector2Array)[0].distance_to(wrist) < 0.01, "its blade begins at the bone of the wrist")
	var arms: Node = skin.get("body").get("view").find_child("matter_arm_r", true, false)
	check(arms is MeshInstance3D and (arms as MeshInstance3D).mesh.get_surface_count() == 1, "its arm is its own mesh once more")
	if arms is MeshInstance3D:
		var a := (arms as MeshInstance3D).mesh.surface_get_arrays(0)
		var u := PackedFloat32Array()
		for i in range(0, (a[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).size(), 4):
			u.append(a[Mesh.ARRAY_CUSTOM0][i])
		check(u.size() > 200 and Array(u).max() > 1.3 and Array(u).min() < 0.1, "from the elbow (0) over the wrist (1) to the finger tips: %.2f to %.2f" % [Array(u).min(), Array(u).max()])
	var book := {}
	var told: Array[String] = []
	(load("res://kit/paint/pnt_pose.gd") as GDScript).call("read", FileAccess.get_file_as_string("res://kit/matter/demo/blows.txt"), told, book)
	check(told.is_empty() and book.size() == 9, "three blows for a hand alone, in three poses each: %s %s" % [book.size(), told])
	for pose: String in book:
		skin.get("body").call("show_pose", book[pose].p, "calm", 1.0)
		var p := MtrArm.of_figure(skin.get("body"), "r", 240.0)
		check(not p.behind, "%s: the arm is before the body" % pose)
		if pose.ends_with(".hit"):
			check(p.fist.x > 0.3 * 240.0, "%s: and far before him when it lands: %.0f px" % [pose, p.fist.x])
	h.step(false)
	var from := PackedVector2Array(h.shape.line)
	skin.get("body").call("turn_to", -1.0)
	h.step(false)
	check(absf((h.shape.line as PackedVector2Array)[0].x + from[0].x) < 0.01, "and looks left when he does")
	who.queue_free()
	await frames(2)


## The arm is a second picture over his own one: whatever a room or a hit does to his material, the arm stays matter, and his own stays what it was.
func _own_light() -> void:
	var s := _hero()
	var mine := ShaderMaterial.new()
	s.material = mine
	s.hframes = 4
	MtrHand.wear(s, "ice", {"points": points, "tall": 240.0, "share": 1.0})
	await frames(2)
	var arm := s.get_node("matter_arm") as Sprite2D
	check(s.material == mine and arm.material != mine, "his picture keeps the light of the room")
	s.material = ShaderMaterial.new()
	s.frame = 2
	s.flip_h = true
	await frames(2)
	check((arm.material as ShaderMaterial).shader.resource_path.ends_with("mtr_flat.gdshader") and arm.frame == 2 and arm.flip_h, "one that comes later changes nothing, and the arm shows what he shows")
	s.queue_free()
	await frames(1)


func _ground() -> void:
	var s := _hero()
	var h := MtrHand.wear(s, "ice", {"points": points, "tall": 240.0, "share": 1.0, "floor": 0.0})
	elbow = Vector2(20, -140)
	var deep := -INF
	var shortest := 9999.0
	for i in 30:
		turn = PI * i / 30.0
		await frames(1)
		h.step(false)
		for p in h.shape.line as PackedVector2Array:
			deep = maxf(deep, p.y)
		shortest = minf(shortest, h.shape.long)
	check(deep < 0.0, "the blade never goes into the ground: its lowest point is %.1f px above it" % -deep)
	check(shortest > 0.3 * 240.0 and h.shape.cut <= 1.0, "it is only as much shorter: %.0f px" % shortest)
	h._how["floor"] = INF
	turn = PI * 0.5
	h.step(false)
	check(h.shape.cut == 1.0 and h.tip().y > 0.0, "in the air it is whole")
	turn = 0.0
	s.queue_free()
	await frames(1)


class Fighter:
	extends Sprite2D
	signal moved(word: String, how: Dictionary)


func _in_a_blow() -> void:
	ActStep.reset()
	var s := Fighter.new()
	s.texture = PlaceholderTexture2D.new()
	root.add_child(s)
	var foe := Node2D.new()
	foe.position = Vector2(200, 0)
	root.add_child(foe)
	var h := MtrHand.wear(s, "ice", {"points": points, "tall": 240.0, "share": 1.0, "stays": 20, "breaks": 3, "floor": 0.0, "with": func(move: String) -> bool: return move != "kick"})
	await frames(3)
	check(h.blade == 0.0 and not h.shape.seen and h.share == 1.0, "without a blow the arm alone")
	s.moved.emit("wind", {"move": "kick"})
	await frames(4)
	check(h.blade == 0.0, "a kick is no blow of this hand")
	s.moved.emit("wind", {"move": "cut"})
	await frames(MtrHand.DRAWN + 1)
	check(h.blade == 1.0 and h.shape.seen, "a blow: the blade is there after %d steps" % MtrHand.DRAWN)
	s.moved.emit("hit", {"move": "cut", "weight": 2, "result": "hit", "at": Vector2(150, -150), "other": foe})
	check(MtrBreak.current == null or MtrBreak.current.get_parent() != foe.get_parent() or MtrBreak.current.list.is_empty(), "a light one does not break")
	s.moved.emit("hit", {"move": "cut", "weight": 3, "result": "blocked", "at": Vector2(150, -150), "other": foe})
	check(not is_instance_valid(MtrBreak.current) or MtrBreak.current.list.is_empty(), "nor does one that was stopped")
	s.moved.emit("hit", {"move": "cut", "weight": 3, "result": "hit", "at": Vector2(150, -150), "other": foe})
	check(is_instance_valid(MtrBreak.current) and MtrBreak.current.list.size() == 1 and ActStep.left() == 0, "a hard one does, and leaves the hit stop to the hero, whose blow makes one")
	await frames(20 + MtrHand.DRAWN + 2)
	check(h.blade == 0.0, "and then the blade is gone again")
	await frames(MtrRules.LASTS)
	s.queue_free()
	foe.queue_free()
	await frames(2)


## A baked sheet that knows hand, neck and hip, as the heroes of the starters do, and nothing else.
class BakedSheet:
	extends RefCounted
	var height_px: int = 80
	var all: Dictionary = {"hand": Vector2(10, -45), "neck": Vector2(-4, -61), "hip": Vector2(-4, -37), "head": Vector2(-4, -69)}

	func points(_clip: String, _phase: String, _t: float) -> Dictionary:
		return all


class Worn:
	extends Node2D
	var sheet := BakedSheet.new()
	var shown: Dictionary = {"clip": "idle", "phase": "loop", "t": 0.0, "facing": 1}
	var body := Sprite2D.new()
	var over := Sprite2D.new()

	func _init() -> void:
		body.texture = PlaceholderTexture2D.new()
		body.scale = Vector2(0.5, 0.5)
		add_child(body)
		add_child(over)


func _sheet() -> void:
	var who := Worn.new()
	root.add_child(who)
	var h := MtrHand.wear(who, "ice", {"share": 1.0})
	check(h != null and h.tall == 80.0, "a hero in a baked sheet: one line and no points")
	await frames(2)
	near((h.last.elbow as Vector2).distance_to(h.last.wrist), MtrArm.BONE * 80.0, 0.6, "his elbow is found: a forearm from the hand")
	check((h.last.elbow as Vector2).y > (h.last.shoulder as Vector2).y, "and it hangs below the shoulder")
	var flat := (who.body.get_node("matter_arm") as Sprite2D).material as ShaderMaterial
	near((flat.get_shader_parameter("thick") as Vector3).x, MtrHand.THICK.x * 80.0 * 2.0, 0.01, "twice as many dots in his picture: twice as many across the arm")
	var right := PackedVector2Array(h.shape.line)
	who.shown.facing = -1
	h.step(false)
	near((h.shape.line as PackedVector2Array)[-1].x, -right[-1].x, 0.01, "and to the left the same mirrored")
	who.sheet.all["elbow"] = Vector2(3, -40)
	who.shown.facing = 1
	h.step(false)
	check(h.last.elbow == Vector2(3, -40), "an elbow that was written down is taken")
	who.sheet.all = {"feet": Vector2.ZERO}
	h.step(false)
	check(h.last.elbow == Vector2(3, -40), "a clip that says nothing leaves it where it was")
	who.queue_free()
	await frames(2)

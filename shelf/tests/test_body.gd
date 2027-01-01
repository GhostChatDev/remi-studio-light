extends TestKit
## Bodies of the shelf at play: what a hand shows, when a blow is told, blending, own proportions, feet that do not sink.

const CHOP: String = "1H_Melee_Attack_Chop"

var heard: Array[String] = []


func run() -> void:
	await _body()
	_places()
	_poses()
	_own_shape()
	_looks()


func _body() -> void:
	var b := ShfBody.make(load("res://art/shelf/knight/Knight.glb"))
	root.add_child(b)
	check(_seen(b).is_empty() and b.things().size() == 7, "a new body has empty hands, though it carries 7 things")
	b.hold(["1H_Sword", "Round_Shield"])
	check(_seen(b) == ["Round_Shield", "1H_Sword"], "hold() shows what is asked for and nothing else")
	b.struck.connect(func(joint: String) -> void: heard.append("struck %s %d" % [joint, roundi(b.at * 60.0)]))
	b.done.connect(func(move: String) -> void: heard.append("done %s" % move))
	b.play("Idle", 0)
	b.auto = false
	for i in 10:
		b.step()
	var hand := b.joint("hand_r")
	b.play(CHOP)
	b.auto = false
	check(b.joint("hand_r").distance_to(hand) < 0.05, "a new move is blended in, the hand does not jump")
	for i in ShfMoves.steps(CHOP) + 5:
		b.step()
	check(heard == ["struck tip_r %d" % ShfMoves.blow(CHOP).hit, "done " + CHOP], "the contact and the end are told once, in time: %s" % [heard])
	b.play("Running_A", 0)
	check(b.auto, "play() goes on by itself")
	var before := b.at
	await frames(6)
	check(b.at > before + 0.08, "with the steps of the physics")
	b.free()


## Every blow of the shelf: the name that `struck` sends is a place on the body, there and in that step, so sparks and boxes fly where the blow lands.
func _places() -> void:
	var b := ShfBody.make(load("res://art/shelf/knight/Knight.glb"))
	root.add_child(b)
	b.position = Vector3(5, 0, 5)
	b.hold(["1H_Sword", "1H_Sword_Offhand"])
	b.auto = false
	var told: Array = []
	b.struck.connect(func(joint: String) -> void: told.append([joint, b.joint(joint), b.at]))
	var wrong: Array[String] = []
	var names: Array[String] = []
	for move: String in ShfMoves.STRIKERS:
		told.clear()
		b.play(move, 0)
		b.auto = false
		for i in ShfMoves.steps(move):
			b.step()
		if told.size() != ShfMoves.blows(move).size():
			wrong.append("%s tells %d blows" % [move, told.size()])
		for one: Array in told:
			if not one[0] in names:
				names.append(one[0])
			b.snap(move, "loop", one[2] * ShfMoves.STEPS / ShfMoves.steps(move))
			var here := b.joint(one[0])
			if one[1].distance_to(here) > 0.01:
				wrong.append("%s: %s was %.2f m from where the picture has it" % [move, one[0], one[1].distance_to(here)])
			if one[1].y < 0.15 or (Vector2(one[1].x, one[1].z) - Vector2(5, 5)).length() < 0.3:
				wrong.append("%s: %s is at the feet of the body: %s" % [move, one[0], one[1]])
	check(wrong.is_empty() and names.size() >= 4, "struck tells a place that joint() knows, in the step that is shown (%s)%s" % [", ".join(names), "" if wrong.is_empty() else ": " + "; ".join(wrong.slice(0, 5))])
	b.snap("Dualwield_Melee_Attack_Chop", "active", 0.0)
	check(b.joint("tip") == b.joint("tip_r") and b.joint("tip_l").distance_to(b.joint("hand_l")) > 0.7 and b.joint("tip_l") != b.joint("tip_r"), "tip is tip_r, and tip_l the end of what the left hand holds")
	b.free()
	var out: Array = []                                  # in a program of its own: here the red line would count against this test
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/parts/wrong_joint.gd"], out, true)
	check("a body has no joint 'tip_x'" in out[0] and out[0].count("ERROR") == 1, "a name that is none is an error, not a place at the feet")


func _seen(b: ShfBody) -> Array[String]:
	var out: Array[String] = []
	for name in b.things():
		if (b.find_child(name, true, false) as Node3D).visible:
			out.append(name)
	return out


func _poses() -> void:
	var b := ShfBody.make(load("res://art/shelf/skeleton_warrior/Skeleton_Warrior.glb"))
	b.give(load("res://art/shelf/bone_weapons/Skeleton_Blade.glb"))
	root.add_child(b)
	b.snap(CHOP, "active", 0.0)
	var contact := b.joint("tip")
	check(contact.z < -0.8 and contact.distance_to(b.joint("hand_r")) > 0.9, "on the first active step the end of the blade is ahead of the body, which looks along -Z: %s" % contact)
	b.snap(CHOP, "startup", 0.8)
	check(b.joint("tip").y > contact.y + 0.8, "just before it was high up")
	b.snap(CHOP, "recovery", 1.0)
	check(b.joint("tip").distance_to(contact) > 0.2, "and afterwards it goes back")
	b.snap("Idle", "loop", 0.0)
	b.pose(CHOP, "startup", 0.1)
	var one := b.joint("hand_r")
	b.pose(CHOP, "startup", 0.1)
	check(one.distance_to(b.joint("hand_r")) > 0.0001 and not b.auto, "pose() blends step by step and leaves the clock to the game")
	b.free()


## Every move, also in other proportions: no foot far under the floor, and who stands stands on it.
func _own_shape() -> void:
	var b := ShfBody.make(load("res://art/shelf/rogue/Rogue_Hooded.glb"))
	root.add_child(b)
	for shape: Dictionary in [{}, {"legs": 1.8, "head": 0.6, "arms": 1.3, "torso": 1.1}]:
		b.shape(shape)
		var low := 0.0
		var worst := ""
		for move in ShfMoves.names():
			if move.begins_with("Spawn") or "Awaken" in move or "Inactive" in move or "Resurrect" in move:
				continue                                   # these come out of the ground
			for k in 9:
				b.snap(move, "loop", k / 8.0)
				for joint: String in ["foot_l", "foot_r"]:
					if b.joint(joint).y < low:
						low = b.joint(joint).y
						worst = move
		check(low > -0.08, "%s: no ball of a foot sinks more than 8 cm (%s: %.3f m)" % ["as it came" if shape.is_empty() else "with long legs", worst, low])
		b.snap("Idle", "loop", 0.0)
		near(minf(b.joint("foot_l").y, b.joint("foot_r").y), 0.026, 0.02, "and standing it stands on the floor")
	check(b.joint("head").y > 1.5, "long legs and a longer trunk lift the head")
	b.free()


## Another colour is a matter of this one body: the next one still looks as it came.
func _looks() -> void:
	var knight: PackedScene = load("res://art/shelf/knight/Knight.glb")
	var red := ShfBody.make(knight)
	var plain := ShfBody.make(knight)
	red.dress(func(own: Material, _part: String) -> void: (own as BaseMaterial3D).albedo_color = Color.RED)
	check(_skin(red).albedo_color == Color.RED and _skin(plain).albedo_color == Color.WHITE, "dress() changes one body, not all of them")
	var picture := ImageTexture.create_from_image(Image.create_empty(4, 4, false, Image.FORMAT_RGB8))
	red.paint(picture)
	check(_skin(red).albedo_texture == picture and _skin(plain).albedo_texture != picture, "so does paint()")
	var from: Texture2D = load("res://art/shelf/knight/knight_texture.png")
	var black := ShfBody.recolored(from, {Vector2i(3, 0): Color("202028")}).get_image()
	var before := from.get_image()
	var steel := _field(black, 3, 0, 0.2)
	check(steel.v < 0.45 and _field(black, 3, 0, 0.2).v > _field(black, 3, 0, 0.8).v, "recolored(): a field gets its new colour and keeps its light and dark side (%s)" % steel)
	check(_field(black, 4, 0, 0.5).is_equal_approx(_field(before, 4, 0, 0.5)) and _field(black, 3, 1, 0.5).is_equal_approx(_field(before, 3, 1, 0.5)), "the fields beside it stay")
	red.free()
	plain.free()


## The colour in the middle of a field of a palette picture, `down` from its upper edge (0..1).
func _field(image: Image, column: int, row: int, down: float) -> Color:
	return image.get_pixel(int((column + 0.4) * image.get_width() / 8.0), int((row + down) * image.get_height() / 4.0))


func _skin(b: ShfBody) -> BaseMaterial3D:
	return (b.find_child("Knight_Body", true, false) as MeshInstance3D).get_active_material(0)

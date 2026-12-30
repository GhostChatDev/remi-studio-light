extends TestKit
## PicSkin on a real ActHero, painted (240 px) and in the rules of pixel480 at 300 px: he runs, jumps, does his whole combo and the last blow,
## to both sides. Every clip he is asked for is there, his feet stay where they stand, and what he tells feel and viewer is where he is drawn.

const R := ActInput.RIGHT
const L := ActInput.LEFT
const A := ActInput.ATTACK
const J := ActInput.JUMP
const FLOOR: int = 1024

var bits: int = 0
var hero: ActHero
var skin: PicSkin
var seen: Dictionary = {}
var slides: float = 0.0
var stood: int = 0


func run() -> void:
	var folder := PicPaper.make("user://paper/sorrel")
	for how: Array in [["painted", 1.0], ["pixel480", 300.0 / 72.0]]:
		for side: int in [1, -1]:
			await _plays(folder, how, side)
	_nobody()
	await _foe(folder)
	await _ghost()
	_lamp_and_smear(folder)
	await _time(folder)


func _stage(folder: String, feel: ActFeel, side: int) -> Node2D:
	var stage := Node2D.new()
	root.add_child(stage)
	var lines: Array = range(16).map(func(_i: int) -> String: return ".".repeat(200))
	stage.add_child(ActMap.make(lines + ["#".repeat(200)], 64))
	hero = ActHero.new()
	hero.set_feel(feel)
	hero.control = func() -> int: return bits
	stage.add_child(hero)
	hero.place(Vector2(6400, FLOOR))
	hero.facing = side
	skin = PicSkin.wear(hero, folder)
	return stage


func _plays(folder: String, how: Array, side: int) -> void:
	var feel := ActFeel.preset(how[0])
	feel = feel if how[1] == 1.0 else feel.scaled(how[1])
	seen = {}
	slides = 0.0
	stood = 0
	var stage := _stage(folder, feel, side)
	var ahead := R if side > 0 else L
	await _go([[0, 20], [ahead, 40], [0, 24], [ahead | J, 20], [ahead, 60], [0, 30]])
	check(seen.has("run") and seen.has("jump"), "%s, side %d: he runs and jumps: %s" % [how[0], side, seen.keys()])
	seen = {}
	var combo: Array = []
	for i in feel.chain.size():
		combo.append_array([[A, 3], [0, 13]])
	await _go(combo + [[0, 60]])
	var clips: Array = feel.chain.map(func(id: String) -> String: return feel.attacks[id].clip)
	check(clips.all(func(c: String) -> bool: return seen.has(c)), "the whole combo %s: %s" % [clips, seen.keys()])
	seen = {}
	await _go([[ActInput.UP | A, 3], [0, 90], [J, 14], [ActInput.DOWN | A, 3], [0, 120], [ActInput.DOWN, 12], [ActInput.DOWN | A, 3], [0, 80]])
	var last: Array = [feel.attacks[feel.specials.up].clip, hero.picture_of(feel.attacks[feel.specials.air_down].clip)]
	last += ["sword_final"] if feel.specials.has("crouch") else []
	check(last.all(func(c: String) -> bool: return seen.has(c)), "launcher, drop and last blow %s: %s" % [last, seen.keys()])
	check(seen.keys().all(func(c: String) -> bool: return skin.has_clip(c)), "every clip he is asked for is there")
	check(stood > 4 and slides < 1.0, "a standing foot stays where it is while he runs: %.1f px of %.0f, in %d steps" % [slides, skin.tall, stood])
	stage.free()


## Holds the buttons: [bits, steps] one after the other.
func _go(todo: Array) -> void:
	var before := {}
	for t: Array in todo:
		bits = t[0]
		for i in int(t[1]):
			await physics_frame
			var state := hero.state()
			seen[state.clip] = true
			var p := skin.look_points()
			if p.feet != hero.drawn_at():
				check(false, "his feet are not where he is")
			# In the middle of a run at full speed: which foot is flat on the floor in two steps after another, and did it move?
			var flat := {}
			for foot: String in ["foot_r", "foot_l"]:
				if state.clip == "run" and before.get("clip", "") == "run" and skin._left == 0 and skin.now.pose["foot_n" if foot == "foot_r" else "foot_f"].y > -0.0001 and absf(hero.vel.x) >= hero.feel.run_speed * 0.98:
					flat[foot] = p[foot].x
					if before.has(foot):
						stood += 1
						slides = maxf(slides, absf(p[foot].x - before[foot]))
			before = flat.merged({"clip": state.clip})
	bits = 0


func _nobody() -> void:
	var who := ActHero.new()
	root.add_child(who)
	Engine.print_error_messages = false        # it says so in one line, and that is wanted here
	var got := PicSkin.wear(who, "res://no/such/pack")
	Engine.print_error_messages = true
	check(got == null and who.skin == null, "no pack: null, and he keeps his picture")
	who.free()


## Who stands before him is looked at; and the light of the room is taken.
func _foe(folder: String) -> void:
	var stage := _stage(folder, ActFeel.preset("painted"), 1)
	var foe := ActFoe.make("walker", {"hp": 99, "speed": 0.0, "touch": false, "rest": 9999, "sight": 0}).scaled(9.2)
	stage.add_child(foe)
	foe.place(Vector2(6400 + 260, FLOOR))
	await _go([[0, 40]])
	var low := skin.shape.gaze
	foe.place(Vector2(6400 - 400, FLOOR))
	await _go([[0, 60]])
	check(low > 3.0 and absf(skin.shape.gaze) < 1.0, "he looks down at a small foe before him (%.0f degrees), not at one behind him (%.0f)" % [low, skin.shape.gaze])
	skin.light(Color("#ffe0c0"), Color("#80d0ff"), Vector2(1, -1))
	await frames(2)
	check(skin.look_body() == skin.body and skin.look_over() == skin.over and skin.body.material.get_shader_parameter("tint") == Color("#ffe0c0"), "body and over for the feel, and the light of the room")
	stage.free()


## FxGhosts takes his shape from the body that is drawn.
func _ghost() -> void:
	var stage := _stage(PicPaper.make("user://paper/sorrel"), ActFeel.preset("painted"), 1)
	await _go([[0, 10]])
	if not ResourceLoader.exists("res://kit/feel/fx_ghosts.gd"):
		stage.free()
		return
	var ghosts: Node2D = load("res://kit/feel/fx_ghosts.gd").new()
	stage.add_child(ghosts)
	ghosts.leave(skin.look_body(), hero, PackedColorArray([Color.RED, Color.GREEN, Color.BLUE]))
	check(ghosts._next.item != null, "he leaves an after-image of himself in a dash")
	stage.free()


## The lamp stays where it is when he turns round; and only a fast blow, never its contact, leaves its way behind the weapon.
func _lamp_and_smear(folder: String) -> void:
	var doll := PicDoll.make(PicPack.open(folder), 300.0)
	root.add_child(doll)
	var sides: Array[float] = []
	for facing: int in [1, -1]:
		doll.show_state({"clip": "idle", "phase": "loop", "t": 0.0, "facing": facing})
		var trunk: PicShape.Layer = doll._layers.filter(func(l: PicShape.Layer) -> bool: return l.mesh.kind == "trunk")[0]
		var i := 5 * 3                                  # a row in the middle: which of its ends is on the left on the screen, and how light is it?
		var left := i if (trunk.points[i].x < trunk.points[i + 2].x) == (facing > 0) else i + 2
		sides.append(trunk.lights[left] - trunk.lights[i + i + 2 - left])
	check(absf(sides[0]) < 0.08 and sides[1] > 0.15, "looking right he has the light he was painted with (%.2f), looking left his other side turns to the lamp (%.2f)" % sides)
	var streaks := {}
	var move := DrwMoves.move("sword_final")
	for i in move.length:
		doll._step = Engine.get_physics_frames() - 1       # as if a step had gone by
		var at := move.place(i)
		doll.show_state({"clip": "sword_final", "phase": at[0], "t": at[1], "facing": 1})
		if not doll._streak.is_empty():
			streaks[i] = doll._streak
	check(streaks.size() > 0 and streaks.size() < 5 and not streaks.has(int(move.contact)), "the weapon leaves its way in the steps %s, the contact is step %d" % [streaks.keys(), move.contact])
	check(streaks.values().all(func(all: Array) -> bool: return all.size() <= 2 and all.all(func(l: PicShape.Layer) -> bool: return l.mesh.kind == "weapon" and l.colours[0].a < 0.4)), "twice, faint, and nothing but the weapon")
	doll.free()


## The whole step of a doll of 300 px: pose, cloth, all pieces bent.
func _time(folder: String) -> void:
	var doll := PicDoll.make(PicPack.open(folder), 300.0)
	root.add_child(doll)
	doll.light(Color.WHITE, Color.WHITE)
	doll._paint(doll.body)
	check(doll.shown.is_empty(), "before he is told what to show he draws nothing, and nothing breaks")
	var spent: Array[float] = []
	for i in 120:
		await physics_frame
		var from := Time.get_ticks_usec()
		doll.show_state({"clip": "run", "phase": "loop", "t": fmod(i / 24.0, 1.0), "facing": 1})
		spent.append((Time.get_ticks_usec() - from) / 1000.0)
	spent.sort()
	print("TIME: a step of the doll %.2f ms in the middle, %.2f ms in the worst of 20" % [spent[60], spent[114]])
	check(spent[60] < 8.0, "a step takes less than half a picture")
	doll.free()

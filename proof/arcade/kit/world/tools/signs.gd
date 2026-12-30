extends "res://kit/world/tools/walk.gd"
## Shows the painted signs (WldSigns) in a real fight or each of them large. It needs a screen (or xvfb-run); words and films as in walk.gd.
##   godot --rendering-driver opengl3 --fixed-fps 60 -s res://kit/world/tools/signs.gd -- place=meadow fight=14 hour=19 out=<folder>          a fight with the painted signs
##   ... fight=14 hour=19 old                      the same fight with the signs of the older kits: the two run step by step alike
##   ... sheet hour=12 name=day big=1.7            every sign large, on the ground of the place
## Also: shots=30 (a picture every 30 steps), calm (less motion), cost (ms a step that the signs take).

var signs: WldSigns = null
var cells: Array = []


func _people() -> void:
	ActJuice.calm = opt.has("calm")
	super()
	if not opt.has("old"):
		signs = WldSigns.over(place, {"counter_at": Vector2(1920 - 376, 44)})


## The heavy one strikes through every guard here, so that both marks are seen.
func _foe(which: String, x: float) -> void:
	super(which, x)
	if which == "hulk" and not foes.is_empty():
		foes[-1].data.pattern["pierces_guard"] = true


func _fight(seconds: float) -> void:
	var every := int(opt.get("shots", "0"))
	if every > 0:                                            # pictures only: nobody looks at the steps between them
		opt.erase("shots")
		_look_every(every, int(seconds * 60))
	var t := Time.get_ticks_usec()
	await super(seconds)
	if opt.has("cost"):                                      # run it with and without "old", --headless: the difference is what the signs take
		print("SIGNS: %.3f ms a step for the whole fight, %d steps" % [(Time.get_ticks_usec() - t) / 1000.0 / (seconds * 60.0), int(seconds * 60)])


func _look_every(every: int, steps: int) -> void:
	for i in steps:
		RenderingServer.render_loop_enabled = i % every >= every - 3
		await physics_frame
		if i % every == every - 1:
			await RenderingServer.frame_post_draw
			_save("%s_%s%04d" % [opt.place.get_file(), opt.name, i])


func _shots() -> void:
	if not opt.has("sheet"):
		await super()
		return
	var x := float(opt.get("at", "2700"))
	hero.place(Vector2(x, place.ground.stands(x, -100000)))
	hero.visible = false
	if fight != null:
		for word: String in ["mote", "show"]:
			fight.get(word).visible = false
	ActWorld.camera.follow(hero)
	for i in 70:
		await physics_frame
	var big := float(opt.get("big", "1.6"))
	signs.options["tall"] = 240.0 * big
	signs.bits.floor_at = func(_at: Vector2) -> float: return INF
	signs.bits.low.z_index = 40                               # nothing before it here
	await physics_frame
	_cells(big)
	for i in 41:                                             # each begins so many steps before the picture that it stands at its best
		for c: Array in cells:
			if c[1] == 40 - i:
				(c[2] as Callable).call(_spot(c[0]))
		await physics_frame
	var words := CanvasLayer.new()
	view.small.add_child(words)
	for c: Array in cells:
		var l := Label.new()
		l.text = c[3]
		l.add_theme_font_size_override("font_size", 23)
		l.add_theme_color_override("font_color", Color("f6efe0"))
		l.add_theme_color_override("font_outline_color", Color("22202a"))
		l.add_theme_constant_override("outline_size", 8)
		l.position = _spot(c[0]) - place.corner + Vector2(-130, 58 if c[0].y < 3 else 44)
		l.custom_minimum_size = Vector2(260, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.add_child(l)
	paused = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	_save("signs_%s" % opt.name)


func _spot(cell: Vector2i) -> Vector2:
	return place.corner + Vector2(170 + cell.x * 312, 195 + cell.y * 262)


## [cell, steps before the picture, what is done there, words]
func _cells(big: float) -> void:
	var n := signs.numbers
	var b := signs.bits
	var right := Vector2.RIGHT
	var low := Vector2(0, 30)
	var mark := func(at: Vector2, crossed_: bool, t: int, type: String = "strike") -> void:
		var f := ActFoe.make("walker")
		f.process_mode = Node.PROCESS_MODE_DISABLED
		view.world.add_child(f)
		f.set_skin(Node2D.new())
		f.size = Vector2i(30, 30)
		f.position = at + Vector2(0, 86)
		f.pattern = {"type": type, "warn": 32, "pierces_guard": crossed_}
		f.st = "warn"
		f.t = t
	cells = [
		[Vector2i(0, 0), 2, func(at: Vector2) -> void: mark.call(at, false, 1), "a blow is coming, step 2"],
		[Vector2i(1, 0), 2, func(at: Vector2) -> void: mark.call(at, false, 12), "from step 4 on"],
		[Vector2i(2, 0), 2, func(at: Vector2) -> void: mark.call(at, true, 12), "no guard stops this one"],
		[Vector2i(3, 0), 2, func(at: Vector2) -> void: mark.call(at, true, 30), "and now it comes"],
		[Vector2i(0, 1), 16, func(at: Vector2) -> void: n.say("8", at + Vector2(0, 90), 1), "light"],
		[Vector2i(1, 1), 16, func(at: Vector2) -> void: n.say("14", at + Vector2(0, 95), 2), "middle"],
		[Vector2i(2, 1), 16, func(at: Vector2) -> void: n.say("36", at + Vector2(0, 110), 3), "heavy"],
		[Vector2i(3, 1), 16, func(at: Vector2) -> void: n.say("128", at + Vector2(0, 120), 4), "great"],
		[Vector2i(4, 1), 16, func(at: Vector2) -> void: n.say("-9", at + Vector2(0, 90), 2, Vector2.ZERO, "own"), "the hero is hurt"],
		[Vector2i(5, 1), 16, func(at: Vector2) -> void: n.say("+20", at + Vector2(0, 90), 2, Vector2.ZERO, "gift"), "the hero is healed"],
		[Vector2i(0, 2), 2, func(at: Vector2) -> void: b.strike(at, right, 1), "a light blow"],
		[Vector2i(1, 2), 5, func(at: Vector2) -> void: b.strike(at, right, 4), "a great blow"],
		[Vector2i(2, 2), 3, func(at: Vector2) -> void: signs.guard(at, right), "a guard stops it"],
		[Vector2i(3, 2), 5, func(at: Vector2) -> void: b.burst(at, 70 * big, Color("ffc46a")), "Mote's spark bursts"],
		[Vector2i(4, 2), 12, func(at: Vector2) -> void: b.ink(at - Vector2(60, 0), Vector2(1, -0.4), 1.0), "ink"],
		[Vector2i(5, 2), 10, func(at: Vector2) -> void: b.splash(at + low, 0.9), "a splash"],
		[Vector2i(0, 3), 9, func(at: Vector2) -> void: b.puff(at + low, Vector2(-2, -0.4), 0.3, "path"), "a step in a run"],
		[Vector2i(1, 3), 10, func(at: Vector2) -> void: for side: float in [-1.0, 1.0]: b.puff(at + low, Vector2(side * 3.4, -0.5), 0.8, "stone"), "a hard landing"],
		[Vector2i(2, 3), 12, func(at: Vector2) -> void: for side: float in [-1.0, 1.0]: b.puff(at + low, Vector2(side * 3.4, -0.5), 0.8, "grass"), "the same on grass"],
		[Vector2i(3, 3), 40, func(at: Vector2) -> void: b.leaves(at + Vector2(0, 76), 150 * big * 0.7, 18), "a beaten foe"],
		[Vector2i(4, 3), 12, func(at: Vector2) -> void: b.chips(at, Vector2(1, -0.5), 4, "wood"); b.chips(at, Vector2(-1, -0.5), 4, "cloth"), "wood, cloth"],
		[Vector2i(4, 0), 2, func(at: Vector2) -> void: mark.call(at, false, 24, "aimed"); _thorn(at + Vector2(-96, 0)), "a shot is coming, and it"],
		[Vector2i(5, 3), 3, _guarded, "health and guard"],
		[Vector2i(5, 0), 40, func(_at: Vector2) -> void: _chain(), "the chain"],
	]


## A shot of a foe that hangs in the air.
func _thorn(at: Vector2) -> void:
	if ActShots.current != null:
		ActShots.current.list.append({"team": ActBox.FOE, "at": at, "v": Vector2(-0.01, 0.002), "damage": 0, "weight": 0, "size": 26, "life": 900, "age": 0, "pull": 0.0, "turn": 0.0, "pierce": false, "through": true, "colour": Color.WHITE, "clip": "", "owner": null, "done": {}})


func _guarded(at: Vector2) -> void:
	var f := Guarded.new()
	f.setup("walker", {"brain": "sleep", "hp": 50, "armour": 5.0})
	f.process_mode = Node.PROCESS_MODE_DISABLED
	view.world.add_child(f)
	f.set_skin(Node2D.new())
	f.size = Vector2i(30, 30)
	f.position = at + Vector2(0, 60)
	f.hp = 31


func _chain() -> void:
	var c := WldSignsBench.new()
	view.world.add_child(c)
	signs.tally.follow(c)
	for i in 68:
		c.grew.emit(i + 1)
	signs.tally._ring = 0


## Something with the signals of a counter.
class WldSignsBench extends Node:
	signal grew(count: int)
	signal ended(count: int, xp: int, by_hurt: bool)
	var left: int = 84
	var numbers: Dictionary = {"lasts": 120}


## A foe with a guard of five, two of them broken.
class Guarded extends ActFoe:
	var plates: float = 3.0

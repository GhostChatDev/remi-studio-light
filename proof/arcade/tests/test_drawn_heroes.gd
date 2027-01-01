extends TestKit
## Drawn bodies in the hands of the rules: a real ActHero and a real ActFoe, dressed with SprSkin, do all they can. No clip they ask for is
## missing in the library, and their feet stand still on the floor. The sheets are baked without paint: only times, places and strides count here.

const J: int = ActInput.JUMP
const A: int = ActInput.ATTACK
const R: int = ActInput.RIGHT
const L: int = ActInput.LEFT
const U: int = ActInput.UP
const D: int = ActInput.DOWN

var plan: Array = []


func run() -> void:
	var map := ActMap.make([".".repeat(60)].duplicate() + range(24).map(func(_i: int) -> String: return ".".repeat(60)) + ["#".repeat(60)])
	root.add_child(map)
	await _hero()
	await _foe()
	map.free()


func _bare(name: String) -> SprSheet:
	var body := DrwBody.open("res://kit/draw/bodies/%s.gd" % name)
	body.data = body.data.duplicate(true)
	body.data.order = []
	SprBake.save(DrwBake.bake(body), "user://bare_%s" % name)
	return SprSheet.open("user://bare_%s" % name)


func _hero() -> void:
	var art := _bare("drw_smith")                                 # short legs: he must ask his sheet, or his feet slide
	var hero := ActHero.new()
	var tells: bool = hero.has_method("wears")                    # ActBody.wears: he learns the stride and the clips from his sheet
	if (ActFeel as Script).get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "_pixel480"):
		hero.feel = ActFeel.preset("pixel480")
		_blows(_bare("drw_winder"), hero.feel)
	else:
		print("NOT CHECKED: blows and boxes, this ActFeel has no preset pixel480")
	hero.control = func() -> int:
		while not plan.is_empty():
			plan[0][0] -= 1
			if plan[0][0] >= 0:
				return plan[0][1]
			plan.pop_front()
		return 0
	root.add_child(hero)
	var skin := SprSkin.wear(hero, art)
	hero.place(Vector2(200, 400))
	plan = [[40, R], [30, L], [20, 0], [30, J], [30, 0], [3, A], [10, 0], [3, A], [10, 0], [3, A], [50, 0], [3, U | A], [40, 0], [12, J], [3, A], [10, 0], [3, A], [10, 0], [3, A], [60, 0],
		[16, J], [3, D | A], [60, 0], [3, D | A], [70, 0], [20, ActInput.DASH | R], [30, 0], [20, D], [10, 0]]
	var seen := {}
	var slid := 0.0
	var stood := 0
	var last := {}
	var wrong := 0
	while not plan.is_empty():
		await physics_frame
		await process_frame
		var s := hero.state()
		seen[s.clip] = true
		var p := hero.look_points()
		wrong += int(p.feet != hero.position or absf(p.hand.x - hero.position.x - art.points(s.clip, s.phase, s.t).hand.x * hero.facing) > 0.01)
		if s.clip == "run" and last.get("clip") == "run" and last.facing == s.facing:
			for foot: String in ["foot_l", "foot_r"]:
				if p[foot].y > hero.position.y - 0.05 and last.p[foot].y > hero.position.y - 0.05:
					stood += 1
					slid += (p[foot].x - last.p[foot].x) * hero.facing
		last = {"clip": s.clip, "facing": s.facing, "p": p}
	check(wrong == 0, "look_points() of the hero is the picture he shows, in every step, also looking left")
	if tells:
		hero.take({"damage": 1})
		seen[hero.state().clip] = true
		slid /= maxi(stood, 1)
		check(stood > 12 and absf(slid) < 0.4, "running, a standing foot stays: it goes %.2f px a step in the mean of %d, he %.1f" % [slid, stood, hero.feel.run_speed])
	else:
		print("NOT CHECKED: feet in the run and the clip of a hurt hero, this ActBody does not ask its sheet")
	check(art.missing.is_empty() and seen.size() >= 9, "all he asked for is there: %s, missing %s" % [seen.keys(), art.missing])
	check(hero.look_body() == skin.body and hero.look_over() == null, "feel and viewer get his picture from him")
	hero.free()


## Each blow has a clip of its own, made for as many steps as its attack, and the blade reaches most of its box.
func _blows(art: SprSheet, feel: ActFeel) -> void:
	var bad: Array[String] = []
	var clips := {}
	for a: ActAttack in feel.attacks.values():
		var steps: Dictionary = art.steps.get(a.clip, {})
		if clips.has(a.clip) or [steps.get("startup", 0), steps.get("active", 0), steps.get("recovery", 0)].map(func(n: float) -> int: return int(n)) != [a.startup, a.active, a.recovery]:
			bad.append("%s %s: %s" % [a.name, a.clip, steps])
			continue
		clips[a.clip] = true
		var reach := 0.0
		for i in a.active:
			var tip: Vector2 = art.points(a.clip, "active", float(i) / maxi(a.active - 1, 1)).tip
			match a.clip:
				"sword_up": reach = maxf(reach, tip.y / a.box.position.y)
				"sword_down": reach = maxf(reach, float(tip.y > 0.0))
				_: reach = maxf(reach, tip.x / a.box.end.x)
		if reach < (0.7 if a.name != "final" else 0.5):               # there the light goes much farther than the steel
			bad.append("%s: the blade reaches %.0f %% of its box" % [a.name, reach * 100])
	check(bad.is_empty(), "%d blows, each with its own picture, steps and reach %s" % [clips.size(), bad])


func _foe() -> void:
	var art := _bare("drw_porter")
	var foe := ActFoe.make("walker", {"hp": 60, "touch": false, "sight": 400})
	root.add_child(foe)
	SprSkin.wear(foe, art)
	foe.place(Vector2(500, 400))
	var seen := {}
	for go: Array in [["move", 30], ["warn", 60], ["stun", 12], ["fly", 40], ["down", 30], ["dizzy", 20]]:
		if go[0] == "warn":
			foe.pattern = {"type": "strike", "warn": 22, "active": 6, "recover": 20, "box": Rect2i(0, -40, 40, 40)}
			ActPattern.begin(foe, foe.pattern)
		if go[0] == "fly":
			foe.vel = Vector2(1, -5)
		foe.go(go[0])
		for i in int(go[1]):
			seen[foe.state().clip] = true
			await physics_frame
			await process_frame
	foe.go("dead")
	seen[foe.state().clip] = true
	foe.show_picture()
	check(art.missing.is_empty() and seen.size() >= 8, "all the porter asked for is there: %s, missing %s" % [seen.keys(), art.missing])
	foe.free()

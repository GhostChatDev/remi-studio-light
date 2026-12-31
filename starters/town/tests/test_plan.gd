extends TestKit
## A sentence becomes a town: the words are heard, the same dice give the same town, and what one can not walk is found out.

const WISHES: Array[String] = ["a small village", "a snowy harbour town on a steep hill with a lighthouse", "a big town by a river, winding lanes, a market, evening",
	"an island with three letters and five houses", "a flat desert town without trees", "a mountain village in autumn, a mill, a pond, at night"]


func run() -> void:
	var hear: Script = load("res://tools/wish.gd")
	var plan: Script = load("res://tools/plan.gd")
	var w: Dictionary = hear.read("A snowy harbour, no river, 3 letters and a dragon!")
	check(w.season == "snow" and w.sea == "side" and w.river == false and w.letters == 3 and w.strange == ["dragon"], "it hears what it knows and says what it does not: %s" % [w])
	for wish in WISHES:
		w = hear.read(wish)
		var good := 0
		for dice in 6:
			var town: Dictionary = plan.new().make(w, dice)
			if town.is_empty():
				continue
			check(JSON.stringify(town) == JSON.stringify(plan.new().make(w, dice)), "%s, dice %d: the same town again" % [wish, dice]) if dice == 0 else null
			var place := GameTown.new(town)
			var says: Dictionary = plan.judge(place, GameData.CAMERA.high, GameData.CAMERA.far, GameData.CAMERA.wide)
			good += int(says.why == "")
			if says.why != "":
				print("      %s, dice %d: %s" % [wish, dice, says.why])
			var rows := "".join(town.land)
			check(not w.river or "~" in rows, "a river was wanted, here is water") if w.river else null
			check(w.steps < 3 or "3" in rows, "a hill was wanted, here is one") if w.steps > 2 else null
			check(place.letters().size() == w.letters, "%d letters" % w.letters) if w.letters > 0 else null
		check(good >= 3, "%s: %d of 6 throws can be walked" % [wish, good])
	for silly: String in ["one house and fifty letters", "1 house", "99999999999999999999 letters", "1000 houses"]:
		for dice in 3:
			var town: Dictionary = plan.new().make(hear.read(silly), dice)
			var letters := GameTown.new(town).letters() if not town.is_empty() else []
			check(town.is_empty() or letters.size() in range(1, 9) and letters.all(func(h: Dictionary) -> bool: return h.who != "Somebody"), "%s, dice %d: letters to bring, each with a name, and their list fits (%d)" % [silly, dice, letters.size()])
	_rules(plan)


## Small lands drawn by hand, in which it is plain who gets where.
func _rules(plan: Script) -> void:
	var one := func(rows: Array, things: Array = []) -> GameTown:
		var dots := rows.map(func(r: String) -> String: return ".".repeat(r.length()))
		return GameTown.new({"land": rows, "floor": dots, "things": dots if things.is_empty() else things, "houses": []})
	var a := Vector2i(0, 0)
	check(one.call(["1>22"]).path(a, Vector2i(3, 0)).size() == 4, "over stairs one gets up")
	check(one.call(["1222"]).path(a, Vector2i(3, 0)).is_empty(), "a step of the land without stairs stops who only walks")
	check(one.call(["1^22"]).path(a, Vector2i(3, 0)).is_empty(), "nobody walks through stairs from their side")
	check(one.call(["1>>3"]).path(a, Vector2i(3, 0)).size() == 4 and one.call(["1>>3"]).level(Vector2i(2, 0)) == 2, "stairs behind stairs go on up")
	check(one.call(["1==1", "~~~~"]).path(a, Vector2i(3, 0)).size() == 4, "over a bridge one gets across")
	check(one.call(["1~~1"]).path(a, Vector2i(3, 0)).is_empty(), "through water nobody walks")
	check(one.call(["1111"], [".T.."]).path(a, Vector2i(3, 0)).is_empty(), "a tree in a lane one square wide closes it")
	var town: Dictionary = plan.new().make(load("res://tools/wish.gd").read("a small village"), 0)
	var bad := town.duplicate(true)
	var door: Vector2i = GameTown.door(bad.houses[-1])
	for d in GameTown.FOUR + [Vector2i.ZERO] as Array[Vector2i]:
		var p := door + d
		if p.y < bad.land.size() and p.x < (bad.land[0] as String).length():
			bad.land[p.y] = (bad.land[p.y] as String).substr(0, p.x) + "~" + (bad.land[p.y] as String).substr(p.x + 1)
	check("door of" in plan.judge(GameTown.new(bad), 27.0, 13.0, 45.0).why, "a house behind water is told as such")
	check(plan.apart(town, town) == 0.0 and plan.apart(town, plan.new().make(load("res://tools/wish.gd").read("a small village"), 3)) > 0.3, "two throws are two different towns")

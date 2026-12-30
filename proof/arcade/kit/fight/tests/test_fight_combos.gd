extends FightBench
## A tireless bot looks for the longest and the hardest combo of everyone. The rules must end each one, and none may take more than half a bar.

const MOST_HITS: Dictionary = {"arena_3d": 9, "classic_2d": 6}


func run() -> void:
	look_at("classic_2d", 0, 2)
	_the_search_is_no_fool()


## Some characters of one kind, from place `first` to before `last`. In parts, because the search takes its time.
func look_at(kind: String, first: int, last: int) -> void:
	for id in FightData.ids(kind).slice(first, last):
		var foe: String = FightData.ids(kind)[(FightData.ids(kind).find(id) + 1) % FightData.ids(kind).size()]
		_written_combos(id, foe)
		for by: String in ["damage", "hits"]:
			for wall: bool in [false, true]:
				var lab := FightLab.new(FightData.load_id(id), FightData.load_id(foe))
				var best := lab.search({"by": by, "wall": wall, "counter": wall, "meter": wall, "width": 14 if by == "damage" else 30})
				var share: int = best.damage * 100 / FightData.load_id(foe).hp
				check(best.hits >= 2 and best.hits <= MOST_HITS[kind] and share <= 50, "%s, most %s%s: %d hits, %d%% of a bar, %d ways tried: %s" % [id, by, " at the wall with meter and a counter hit" if wall else "", best.hits, share, lab.tried, ", ".join(best.path)])


func _written_combos(id: String, foe: String) -> void:
	var bad: Array[String] = []
	var c := FightData.load_id(id)
	for combo: Dictionary in c.combos:
		for start: String in combo.start:
			var lab := FightLab.new(c, FightData.load_id(foe))
			var m := c.get_move(start)
			if m.from & (FightMove.From.STAND | FightMove.From.CROUCH) == 0:
				continue
			var got := lab.play([start] + combo.then, {"counter": combo.get("if", "") == "crumple" or combo.has("if") and m.effect == FightMove.Effect.NONE, "wall": combo.get("if", "") == "wall", "meter": combo.has("cost")})
			if not got.whole:
				bad.append("%s %s: %d hits" % [start, combo.then, got.hits])
	check(bad.is_empty(), "%s: all %d combos in the data work %s" % [id, c.combos.size(), bad])


## Take the rules away and the same bot does find an endless one.
func _the_search_is_no_fool() -> void:
	var raw: Dictionary = FightData.load_id("tove").raw.duplicate(true)
	raw.moves.crouch_jab.adv = [16, 0]
	raw.moves.crouch_jab.push = [0, 0]
	check(not FightData.from_dict(raw).problems().is_empty(), "the checker sees a jab that is endless")
	var path: Array = []
	path.resize(20)
	path.fill("crouch_jab")
	var lab := FightLab.new(FightData.from_dict(raw), FightData.load_id("idris"))
	lab.sim.rules.combo_cap = 1000
	lab.sim.rules.stun_decay_after = 1000
	var wild: int = lab.play(path).hits
	lab = FightLab.new(FightData.from_dict(raw), FightData.load_id("idris"))
	var tame: int = lab.play(path).hits
	check(wild == 20 and tame <= FightRules.arena_3d().combo_cap, "without the limits the bot hits %d times, with them %d" % [wild, tame])

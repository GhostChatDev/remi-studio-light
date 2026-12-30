extends FightBench
## Who knows only one move must lose to a good computer fighter, whatever move it is.

const NAMED: Array = [["tove", ["crane"]], ["tove", ["roundhouse"]], ["idris", ["toll"]], ["idris", ["axe"]], ["idris", ["side_kick"]], ["nima", ["gust"]], ["nima", ["tailspin", "tailspin_two"]], ["orso", ["bulwark"]], ["orso", ["grapple_big"]], ["tove", ["jab", "jab_cross", "jab_body"]],
	["suna", ["heavy_kick"]], ["suna", ["shot_heavy"]], ["bram", ["crouch_heavy_kick"]], ["bram", ["heavy_kick"]], ["bram", ["jump_heavy_kick"]], ["bram", ["throw"]]]


func run() -> void:
	_memory()
	named("classic_2d")
	everyone("classic_2d")


## The worst ones we know, a few matches each against levels 4 and 5.
func named(kind: String) -> void:
	for level: int in [4, 5]:
		var count: int = 4 if level == 4 else 2
		for row: Array in NAMED:
			if not FightData.ids(kind).has(row[0]):
				continue
			var got: Dictionary = _matches(row[0], row[1], level, count)
			check(got.lost * 4 <= count and got.rounds[1] > got.rounds[0], "%s against level %d: wins %d of %d matches, rounds %d to %d" % [got.name, level, got.lost, count, got.rounds[0], got.rounds[1]])


## Every move and every string of the characters from place `first` to before `last`, one match each.
func everyone(kind: String, first: int = 0, last: int = 2) -> void:
	var all: int = 0
	var lost: Array[String] = []
	for id in FightData.ids(kind).slice(first, last):
		for path in FightOneTrick.all(FightData.load_id(id)):
			var got: Dictionary = _matches(id, path, 5, 1)
			all += 1
			if got.lost > 0:
				lost.append(got.name)
	check(all >= 40 and lost.size() * 100 <= all * 6, "%s: level 5 loses to %d of %d one-move players %s" % [kind, lost.size(), all, str(lost)])


## Matches one way of attacking wins or draws against this level, with the other characters on the other side in turn.
func _matches(id: String, path: Array, level: int, count: int) -> Dictionary:
	var data := FightData.load_id(id)
	var ids := FightData.ids(data.kind)
	var out: Dictionary = {"lost": 0, "rounds": [0, 0], "name": ""}
	for i in count:
		var bot := FightOneTrick.new(data, path)
		var sim := FightSim.new(FightRules.of_kind(data.kind), data, FightData.load_id(ids[(i + ids.find(id) + 1) % ids.size()]), i + 1)
		var cpu := FightCpu.new(level, i * 17 + 2)
		while sim.phase != "over":
			sim.step(bot.press(sim, 0), cpu.think(sim, 1))
		out.name = bot.text
		out.lost += 1 if sim.winner != 1 else 0
		out.rounds[0] += sim.wins[0]
		out.rounds[1] += sim.wins[1]
	return out


## What the memory keeps from a row of looks at the other fighter.
func _memory() -> void:
	var tove := FightData.load_id("tove")
	var habit := FightHabit.new()
	var jab: int = tove.place("jab")
	var cross: int = tove.place("jab_cross")
	var boot: int = tove.place("boot")
	_show(habit, tove, [boot])
	check(habit.expected(2, 3).is_empty(), "one kick is no habit")
	_show(habit, tove, [jab, cross])
	_show(habit, tove, [jab])
	check(habit.count == 3 and habit.expected(2, 3) == PackedInt32Array([jab, cross]), "two of three begin with a jab: it expects the jab and what followed it before")
	check(habit.expected(3, 3).is_empty(), "but not when it wants to see it three times")
	for i in 3:
		_show(habit, tove, [boot])
	check(habit.expected(2, 3) == PackedInt32Array([boot]), "it learns anew when the other one changes")
	habit.look(tove, true, jab, 1)
	habit.look(tove, true, tove.place("icebreaker"), 1)
	check(habit.count == 7 and habit.ways[-1] == PackedInt32Array([tove.place("icebreaker")]), "a jab that turns into a two-button move at once was never a jab")
	habit.clear()
	check(habit.expected(1, 8).is_empty(), "a new fight begins without memory")


func _show(habit: FightHabit, data: FightData, moves: Array) -> void:
	for move_id: int in moves:
		for t in range(1, 20):
			habit.look(data, true, move_id, t)
	habit.look(data, false, -1, 0)

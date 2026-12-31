extends TestKit
## The rules without a picture: every board can be won, and nobody walks through stones.


func run() -> void:
	var won := 0
	var least := GameData.STEPS
	for number in 300:
		var game := GameRules.new(number)
		check(game.lights.size() == GameData.LIGHTS and game.stones.size() == GameData.STONES, "board %d is whole: %d lights, %d stones (if not, SIZE is too small for them)" % [number, game.lights.size(), game.stones.size()]) if number < 3 else null
		while not game.over():                             # always to the nearest light
			var ways := game.lights.map(func(l: Vector2i) -> Array[Vector2i]: return game.way_to(l))
			ways.sort_custom(func(a: Array, b: Array) -> bool: return a.size() < b.size())
			if ways[0].is_empty() or not game.step(ways[0][0] - game.hero):
				break
		won += int(game.won())
		least = mini(least, game.steps_left)
	check(won == 300, "all 300 boards can be won before dusk: %d, at least %d steps left" % [won, least])

	var game := GameRules.new(4)
	var twin := GameRules.new(4)
	check(game.lights == twin.lights and game.stones == twin.stones, "the same number gives the same board")
	check(not game.step(Vector2i.LEFT) and game.steps_left == GameData.STEPS, "over the edge nobody goes, and it costs no step")
	check(not game.step(Vector2i(1, 1)), "nobody goes slantwise")
	game.stones = [game.hero + Vector2i.RIGHT]
	check(not game.step(Vector2i.RIGHT), "a stone holds him")
	var told: Array[Vector2i] = []
	game.gathered.connect(func(cell: Vector2i) -> void: told.append(cell))
	game.lights = [game.hero + Vector2i.UP]
	check(game.step(Vector2i.UP) and told.size() == 1 and game.won(), "the last light wins")
	check(not game.step(Vector2i.DOWN), "after that nothing moves")
	twin.steps_left = 1
	twin.stones.clear()
	twin.lights = [Vector2i(9, 0)]
	twin.step(Vector2i.RIGHT)
	check(twin.over() and not twin.won(), "without a step left it is lost")

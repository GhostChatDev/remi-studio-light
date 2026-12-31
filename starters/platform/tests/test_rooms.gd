extends TestKit
## Every room is whole, and a player who presses what everybody presses gets through.

const MOST_STEPS: int = 60 * 20            # 20 s for a room


func run() -> void:
	ActInput.setup()
	for i in GameData.ROOMS.size():
		var lines: Array = GameData.ROOMS[i]
		check(ActMap.problems(lines).is_empty(), "room %d is whole %s" % [i + 1, ActMap.problems(lines)])
		var room := GameRoom.new(lines)
		var bot := WalkBot.new()
		bot.room = room
		room.hero.control = bot.think
		root.add_child(room)
		var out := [false]
		room.left.connect(func() -> void: out[0] = true)
		var steps := 0
		while not out[0] and steps < MOST_STEPS:
			await frames(1)
			steps += 1
		check(out[0], "room %d: the bot is out after %.1f s, with %d falls (he ended at %s)" % [i + 1, steps / 60.0, room.falls, room.hero.position])
		room.queue_free()
		await frames(2)

	var last := GameRoom.new(GameData.ROOMS[2])
	root.add_child(last)
	await frames(2)
	last.hero.control = func() -> int: return 0
	last.hero.place(last.map.spawn("G"))
	last.hero.place(Vector2(13.5, 10) * GameData.TILE)
	last.hero.control = func() -> int: return ActInput.RIGHT
	await frames(60)
	check(last.hero.position.x < 15.5 * GameData.TILE and not last.pulled, "a shut door holds him")
	last.hero.place(Vector2(5.0, 10) * GameData.TILE)
	await frames(30)
	check(last.falls > 0, "spikes hurt")
	await frames(GameData.BACK_STEPS)
	last.hero.control = func() -> int: return 0
	await frames(GameData.BACK_STEPS + 4)
	check(last.hero.position.distance_to(last.map.spawn("P")) < GameData.TILE * 5 and last.hero.st != "dead", "and he stands at the start again")
	last.queue_free()

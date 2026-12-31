extends TestKit
## Every room is whole, and a player who presses what everybody presses gets through.

const MOST_STEPS: int = 60 * 20            # 20 s for a room
## Only for this test, so the rooms of the game can be what they like.
const TRIAL: Array = [
	"####################",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.........D........#",
	"#.L..P..^.D......G.#",
	"####################",
]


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

	var room := GameRoom.new(TRIAL)
	var hands := [0]
	room.hero.control = func() -> int: return hands[0]
	root.add_child(room)
	await frames(2)
	var start := room.map.spawn("P")
	room.hero.place(Vector2(9.5, 10) * GameData.TILE)
	hands[0] = ActInput.RIGHT
	await frames(40)
	check(room.hero.position.x < 10.5 * GameData.TILE and not room.pulled, "a shut door holds him")
	hands[0] = 0
	room.hero.place(Vector2(8.5, 10) * GameData.TILE)
	await frames(20)
	check(room.falls == 1, "spikes hurt")
	await frames(GameData.BACK_STEPS + 10)
	check(room.hero.position.distance_to(start) < GameData.TILE and room.hero.st != "dead", "and he stands at the start again")
	room.hero.place(room.map.spawn("L"))
	await frames(4)
	check(room.pulled and room.door.all(func(plank: ActSolid) -> bool: return not plank.on), "the lever opens the door")
	room.queue_free()
